//! # Luminthor Engine — Parser Module
//!
//! Parses a stream of tokens into a typed AST using hand-written recursive
//! descent parsing. This provides better error messages and more control
//! than a combinator-based approach for our educational use case.
//!
//! Grammar (simplified EBNF):
//! ```text
//! program     → statement* EOF
//! statement   → var_decl | assignment | if_stmt | while_stmt | for_stmt
//!             | fn_decl | return_stmt | print_stmt | break_stmt
//!             | continue_stmt | block | expr_stmt
//! var_decl    → ("var" | "const") IDENT "=" expression
//! assignment  → IDENT ("[" expression "]")* ("=" | "+=" | "-=" | "*=" | "/=") expression
//! if_stmt     → "if" expression "{" statement* "}" ("else" "{" statement* "}")?
//! while_stmt  → "while" expression "{" statement* "}"
//! for_stmt    → "for" IDENT "in" expression "{" statement* "}"
//! fn_decl     → "fn" IDENT "(" params? ")" "{" statement* "}"
//! return_stmt → "return" expression?
//! print_stmt  → "print" "(" expression ")"
//! block       → "{" statement* "}"
//! expr_stmt   → expression
//!
//! expression  → or_expr
//! or_expr     → and_expr ("or" and_expr)*
//! and_expr    → equality ("and" equality)*
//! equality    → comparison (("==" | "!=") comparison)*
//! comparison  → addition (("<" | ">" | "<=" | ">=") addition)*
//! addition    → multiply (("+" | "-") multiply)*
//! multiply    → unary (("*" | "/" | "%") unary)*
//! unary       → ("-" | "not") unary | call
//! call        → primary ("(" arguments? ")" | "[" expression "]")*
//! primary     → INT | FLOAT | STRING | "true" | "false" | "null"
//!             | IDENT | read_expr | array | "(" expression ")"
//! array       → "[" (expression ("," expression)* ","?)? "]"
//! read_expr   → "read" "(" expression? ")"
//! ```

use crate::ast::*;
use crate::errors::CompileError;
use crate::lexer::TokenInfo;

/// Parser state holding the token stream and current position.
pub struct Parser {
    tokens: Vec<TokenInfo>,
    pos: usize,
    errors: Vec<CompileError>,
    source: String,
}

impl Parser {
    /// Create a new parser from a token stream.
    pub fn new(tokens: Vec<TokenInfo>, source: String) -> Self {
        // Filter out comments for parsing
        let tokens: Vec<TokenInfo> = tokens
            .into_iter()
            .filter(|t| !t.token_type.starts_with("Comment"))
            .collect();

        Self {
            tokens,
            pos: 0,
            errors: Vec::new(),
            source,
        }
    }

    /// Parse the entire program.
    pub fn parse_program(&mut self) -> Result<Program, Vec<CompileError>> {
        let mut statements = Vec::new();

        while !self.is_at_end() {
            if self.check_type("Delimiter(;)") {
                self.advance();
                continue;
            }
            match self.parse_statement() {
                Ok(stmt) => statements.push(stmt),
                Err(e) => {
                    self.errors.push(e);
                    self.synchronize();
                }
            }
        }

        if self.errors.is_empty() {
            Ok(Program { statements })
        } else {
            Err(self.errors.clone())
        }
    }

    // ── Statement Parsing ────────────────────────────────────

    fn parse_statement(&mut self) -> Result<Stmt, CompileError> {
        let token = self.peek().ok_or_else(|| {
            CompileError::parser("Fim inesperado do código", Some(self.current_span()), vec![])
        })?;

        match token.token_type.as_str() {
            "Keyword(var)" => self.parse_var_decl(true),
            "Keyword(const)" => self.parse_var_decl(false),
            "Keyword(if)" => self.parse_if_stmt(),
            "Keyword(while)" => self.parse_while_stmt(),
            "Keyword(for)" => self.parse_for_stmt(),
            "Keyword(fn)" => self.parse_fn_decl(),
            "Keyword(return)" => self.parse_return_stmt(),
            "Keyword(print)" => self.parse_print_stmt(),
            "Keyword(break)" => self.parse_break_stmt(),
            "Keyword(continue)" => self.parse_continue_stmt(),
            "Delimiter({)" => self.parse_block(),
            _ => self.parse_assignment_or_expr(),
        }
    }

    fn parse_var_decl(&mut self, mutable: bool) -> Result<Stmt, CompileError> {
        let start_token = self.advance().unwrap(); // consume 'var' or 'const'
        let span_start = start_token.start;
        let line = start_token.line;
        let col = start_token.column;

        let name_token = self.expect_identifier()?;
        let name = name_token.lexeme.clone();

        let initializer = if self.check_type("Operator(=)") {
            self.advance(); // consume '='
            Some(self.parse_expression()?)
        } else {
            None
        };

        let span_end = self.prev_end();

        Ok(Stmt {
            kind: StmtKind::VarDecl {
                name,
                initializer,
                mutable,
            },
            span: Span::new(span_start, span_end, line, col),
        })
    }

    fn parse_if_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'if'
        let condition = self.parse_expression()?;

        self.expect_type("Delimiter({)", "'{'")?;
        let then_branch = self.parse_block_body()?;
        self.expect_type("Delimiter(})", "'}'")?;

        let else_branch = if self.check_type("Keyword(else)") {
            self.advance(); // consume 'else'
            if self.check_type("Keyword(if)") {
                // else if — wrap in a single-statement block
                let else_if = self.parse_if_stmt()?;
                Some(vec![else_if])
            } else {
                self.expect_type("Delimiter({)", "'{'")?;
                let stmts = self.parse_block_body()?;
                self.expect_type("Delimiter(})", "'}'")?;
                Some(stmts)
            }
        } else {
            None
        };

        Ok(Stmt {
            kind: StmtKind::If {
                condition,
                then_branch,
                else_branch,
            },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_while_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'while'
        let condition = self.parse_expression()?;

        self.expect_type("Delimiter({)", "'{'")?;
        let body = self.parse_block_body()?;
        self.expect_type("Delimiter(})", "'}'")?;

        Ok(Stmt {
            kind: StmtKind::While { condition, body },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_for_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'for'
        let var_token = self.expect_identifier()?;
        let variable = var_token.lexeme.clone();

        self.expect_type("Keyword(in)", "'in'")?;
        let iterable = self.parse_expression()?;

        self.expect_type("Delimiter({)", "'{'")?;
        let body = self.parse_block_body()?;
        self.expect_type("Delimiter(})", "'}'")?;

        Ok(Stmt {
            kind: StmtKind::For {
                variable,
                iterable,
                body,
            },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_fn_decl(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'fn'
        let name_token = self.expect_identifier()?;
        let name = name_token.lexeme.clone();

        self.expect_type("Delimiter(()", "'('")?;

        let mut params = Vec::new();
        if !self.check_type("Delimiter())") {
            let first = self.expect_identifier()?;
            params.push(first.lexeme.clone());
            while self.check_type("Delimiter(,)") {
                self.advance(); // consume ','
                let param = self.expect_identifier()?;
                params.push(param.lexeme.clone());
            }
        }

        self.expect_type("Delimiter())", "')'")?;
        self.expect_type("Delimiter({)", "'{'")?;
        let body = self.parse_block_body()?;
        self.expect_type("Delimiter(})", "'}'")?;

        Ok(Stmt {
            kind: StmtKind::FnDecl { name, params, body },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_return_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'return'

        let value = if !self.is_at_end()
            && !self.check_type("Delimiter(})")
            && !self.check_type("Delimiter(;)")
        {
            Some(self.parse_expression()?)
        } else {
            None
        };

        Ok(Stmt {
            kind: StmtKind::Return { value },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_print_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume 'print'
        self.expect_type("Delimiter(()", "'('")?;
        let value = self.parse_expression()?;
        self.expect_type("Delimiter())", "')'")?;

        Ok(Stmt {
            kind: StmtKind::Print { value },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_break_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap();
        Ok(Stmt {
            kind: StmtKind::Break,
            span: Span::new(start.start, start.end, start.line, start.column),
        })
    }

    fn parse_continue_stmt(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap();
        Ok(Stmt {
            kind: StmtKind::Continue,
            span: Span::new(start.start, start.end, start.line, start.column),
        })
    }

    fn parse_block(&mut self) -> Result<Stmt, CompileError> {
        let start = self.advance().unwrap(); // consume '{'
        let statements = self.parse_block_body()?;
        self.expect_type("Delimiter(})", "'}'")?;

        Ok(Stmt {
            kind: StmtKind::Block { statements },
            span: Span::new(start.start, self.prev_end(), start.line, start.column),
        })
    }

    fn parse_block_body(&mut self) -> Result<Vec<Stmt>, CompileError> {
        let mut stmts = Vec::new();
        while !self.check_type("Delimiter(})") && !self.is_at_end() {
            if self.check_type("Delimiter(;)") {
                self.advance();
                continue;
            }
            match self.parse_statement() {
                Ok(stmt) => stmts.push(stmt),
                Err(e) => {
                    self.errors.push(e);
                    self.synchronize();
                }
            }
        }
        Ok(stmts)
    }

    fn parse_assignment_or_expr(&mut self) -> Result<Stmt, CompileError> {
        let expr = self.parse_expression()?;

        // Check if this is an assignment to a variable or to an element
        if let Some((name, indices)) = Self::assignment_target(&expr) {
            if self.check_assign_op() {
                let op_token = self.advance().unwrap();
                let value_expr = self.parse_expression()?;

                let final_value = match op_token.token_type.as_str() {
                    "Operator(=)" => value_expr,
                    "Operator(+=)" => Expr {
                        span: value_expr.span.clone(),
                        kind: ExprKind::BinaryOp {
                            left: Box::new(expr.clone()),
                            op: BinaryOperator::Add,
                            right: Box::new(value_expr),
                        },
                    },
                    "Operator(-=)" => Expr {
                        span: value_expr.span.clone(),
                        kind: ExprKind::BinaryOp {
                            left: Box::new(expr.clone()),
                            op: BinaryOperator::Subtract,
                            right: Box::new(value_expr),
                        },
                    },
                    "Operator(*=)" => Expr {
                        span: value_expr.span.clone(),
                        kind: ExprKind::BinaryOp {
                            left: Box::new(expr.clone()),
                            op: BinaryOperator::Multiply,
                            right: Box::new(value_expr),
                        },
                    },
                    "Operator(/=)" => Expr {
                        span: value_expr.span.clone(),
                        kind: ExprKind::BinaryOp {
                            left: Box::new(expr.clone()),
                            op: BinaryOperator::Divide,
                            right: Box::new(value_expr),
                        },
                    },
                    _ => value_expr,
                };

                let kind = if indices.is_empty() {
                    StmtKind::Assignment { target: name, value: final_value }
                } else {
                    StmtKind::IndexAssignment { target: name, indices, value: final_value }
                };
                return Ok(Stmt { span: expr.span.clone(), kind });
            }
        }

        if self.check_assign_op() {
            let op = self.peek().unwrap();
            return Err(CompileError::parser(
                format!("Não é possível atribuir um valor com '{}' a esta expressão", op.lexeme),
                Some(Span::new(op.start, op.end, op.line, op.column)),
                vec!["variável".into(), "elemento de vetor, como v[0]".into()],
            ));
        }

        // Optional semicolons
        if self.check_type("Delimiter(;)") {
            self.advance();
        }

        Ok(Stmt {
            span: expr.span.clone(),
            kind: StmtKind::ExprStmt { expr },
        })
    }

    /// The variable and indices an assignment changes: `x` → (x, []),
    /// `m[i][j]` → (m, [i, j]). Other expressions cannot be assigned to.
    fn assignment_target(expr: &Expr) -> Option<(String, Vec<Expr>)> {
        match &expr.kind {
            ExprKind::Identifier(name) => Some((name.clone(), Vec::new())),
            ExprKind::Index { target, index } => {
                let (name, mut indices) = Self::assignment_target(target)?;
                indices.push((**index).clone());
                Some((name, indices))
            }
            _ => None,
        }
    }

    // ── Expression Parsing (Pratt-style precedence climbing) ──

    fn parse_expression(&mut self) -> Result<Expr, CompileError> {
        self.parse_or()
    }

    fn parse_or(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_and()?;

        while self.check_type("Keyword(or)") {
            self.advance();
            let right = self.parse_and()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op: BinaryOperator::Or,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_and(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_equality()?;

        while self.check_type("Keyword(and)") {
            self.advance();
            let right = self.parse_equality()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op: BinaryOperator::And,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_equality(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_comparison()?;

        while self.check_type("Operator(==)") || self.check_type("Operator(!=)") {
            let op_token = self.advance().unwrap();
            let op = match op_token.token_type.as_str() {
                "Operator(==)" => BinaryOperator::Equal,
                "Operator(!=)" => BinaryOperator::NotEqual,
                _ => unreachable!(),
            };
            let right = self.parse_comparison()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_comparison(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_addition()?;

        while self.check_type("Operator(<)")
            || self.check_type("Operator(>)")
            || self.check_type("Operator(<=)")
            || self.check_type("Operator(>=)")
        {
            let op_token = self.advance().unwrap();
            let op = match op_token.token_type.as_str() {
                "Operator(<)" => BinaryOperator::Less,
                "Operator(>)" => BinaryOperator::Greater,
                "Operator(<=)" => BinaryOperator::LessEqual,
                "Operator(>=)" => BinaryOperator::GreaterEqual,
                _ => unreachable!(),
            };
            let right = self.parse_addition()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_addition(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_multiplication()?;

        while self.check_type("Operator(+)") || self.check_type("Operator(-)") {
            let op_token = self.advance().unwrap();
            let op = match op_token.token_type.as_str() {
                "Operator(+)" => BinaryOperator::Add,
                "Operator(-)" => BinaryOperator::Subtract,
                _ => unreachable!(),
            };
            let right = self.parse_multiplication()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_multiplication(&mut self) -> Result<Expr, CompileError> {
        let mut left = self.parse_unary()?;

        while self.check_type("Operator(*)")
            || self.check_type("Operator(/)")
            || self.check_type("Operator(%)")
        {
            let op_token = self.advance().unwrap();
            let op = match op_token.token_type.as_str() {
                "Operator(*)" => BinaryOperator::Multiply,
                "Operator(/)" => BinaryOperator::Divide,
                "Operator(%)" => BinaryOperator::Modulo,
                _ => unreachable!(),
            };
            let right = self.parse_unary()?;
            left = Expr {
                span: Span::new(
                    left.span.start,
                    right.span.end,
                    left.span.line,
                    left.span.column,
                ),
                kind: ExprKind::BinaryOp {
                    left: Box::new(left.clone()),
                    op,
                    right: Box::new(right),
                },
            };
        }

        Ok(left)
    }

    fn parse_unary(&mut self) -> Result<Expr, CompileError> {
        if self.check_type("Operator(-)") {
            let start = self.advance().unwrap();
            let operand = self.parse_unary()?;
            return Ok(Expr {
                span: Span::new(start.start, operand.span.end, start.line, start.column),
                kind: ExprKind::UnaryOp {
                    op: UnaryOperator::Negate,
                    operand: Box::new(operand),
                },
            });
        }

        if self.check_type("Keyword(not)") {
            let start = self.advance().unwrap();
            let operand = self.parse_unary()?;
            return Ok(Expr {
                span: Span::new(start.start, operand.span.end, start.line, start.column),
                kind: ExprKind::UnaryOp {
                    op: UnaryOperator::Not,
                    operand: Box::new(operand),
                },
            });
        }

        self.parse_call()
    }

    fn parse_call(&mut self) -> Result<Expr, CompileError> {
        let mut expr = self.parse_primary()?;

        // Handle function calls `ident(args...)` and element access `expr[i]`
        loop {
            if self.check_type("Delimiter([)") {
                self.advance(); // consume '['
                let index = self.parse_expression()?;
                let end_token = self.expect_type("Delimiter(])", "']'")?;
                expr = Expr {
                    span: Span::new(expr.span.start, end_token.end, expr.span.line, expr.span.column),
                    kind: ExprKind::Index {
                        target: Box::new(expr),
                        index: Box::new(index),
                    },
                };
                continue;
            }
            if !self.check_type("Delimiter(()") {
                break;
            }
            if let ExprKind::Identifier(ref name) = expr.kind {
                let callee = name.clone();
                self.advance(); // consume '('

                let mut args = Vec::new();
                if !self.check_type("Delimiter())") {
                    args.push(self.parse_expression()?);
                    while self.check_type("Delimiter(,)") {
                        self.advance();
                        args.push(self.parse_expression()?);
                    }
                }

                let end_token = self.expect_type("Delimiter())", "')'")?;

                expr = Expr {
                    span: Span::new(
                        expr.span.start,
                        end_token.end,
                        expr.span.line,
                        expr.span.column,
                    ),
                    kind: ExprKind::Call { callee, args },
                };
            } else {
                break;
            }
        }

        Ok(expr)
    }

    fn parse_primary(&mut self) -> Result<Expr, CompileError> {
        let token = self.advance().ok_or_else(|| {
            CompileError::parser(
                "Fim inesperado do código: era esperada uma expressão",
                Some(self.current_span()),
                vec!["número".into(), "texto".into(), "identificador".into()],
            )
        })?;

        match token.token_type.as_str() {
            "Literal(integer)" => {
                let val: i64 = token.lexeme.parse().map_err(|_| {
                    CompileError::parser(
                        format!("Número inteiro inválido: {}", token.lexeme),
                        Some(Span::new(token.start, token.end, token.line, token.column)),
                        vec![],
                    )
                })?;
                Ok(Expr {
                    span: Span::new(token.start, token.end, token.line, token.column),
                    kind: ExprKind::IntLiteral(val),
                })
            }
            "Literal(float)" => {
                let val: f64 = token.lexeme.parse().map_err(|_| {
                    CompileError::parser(
                        format!("Número decimal inválido: {}", token.lexeme),
                        Some(Span::new(token.start, token.end, token.line, token.column)),
                        vec![],
                    )
                })?;
                Ok(Expr {
                    span: Span::new(token.start, token.end, token.line, token.column),
                    kind: ExprKind::FloatLiteral(val),
                })
            }
            "Literal(string)" => {
                // Remove surrounding quotes from lexeme
                let val = if token.lexeme.starts_with('"') && token.lexeme.ends_with('"') {
                    token.lexeme[1..token.lexeme.len() - 1].to_string()
                } else {
                    token.lexeme.clone()
                };
                Ok(Expr {
                    span: Span::new(token.start, token.end, token.line, token.column),
                    kind: ExprKind::StringLiteral(val),
                })
            }
            "Keyword(true)" => Ok(Expr {
                span: Span::new(token.start, token.end, token.line, token.column),
                kind: ExprKind::BoolLiteral(true),
            }),
            "Keyword(false)" => Ok(Expr {
                span: Span::new(token.start, token.end, token.line, token.column),
                kind: ExprKind::BoolLiteral(false),
            }),
            "Keyword(null)" => Ok(Expr {
                span: Span::new(token.start, token.end, token.line, token.column),
                kind: ExprKind::NullLiteral,
            }),
            "Identifier" => Ok(Expr {
                span: Span::new(token.start, token.end, token.line, token.column),
                kind: ExprKind::Identifier(token.lexeme.clone()),
            }),
            "Delimiter([)" => {
                let mut elements = Vec::new();
                while !self.check_type("Delimiter(])") {
                    elements.push(self.parse_expression()?);
                    if self.check_type("Delimiter(,)") {
                        self.advance(); // a trailing comma is allowed
                    } else {
                        break;
                    }
                }
                self.expect_type("Delimiter(])", "']'")?;
                Ok(Expr {
                    span: Span::new(token.start, self.prev_end(), token.line, token.column),
                    kind: ExprKind::ArrayLiteral(elements),
                })
            }
            "Keyword(read)" => {
                self.expect_type("Delimiter(()", "'('")?;
                let prompt = if self.check_type("Delimiter())") {
                    None
                } else {
                    Some(Box::new(self.parse_expression()?))
                };
                self.expect_type("Delimiter())", "')'")?;
                Ok(Expr {
                    span: Span::new(token.start, self.prev_end(), token.line, token.column),
                    kind: ExprKind::Read { prompt },
                })
            }
            "Delimiter(()" => {
                let inner = self.parse_expression()?;
                self.expect_type("Delimiter())", "')'")?;
                Ok(Expr {
                    span: Span::new(
                        token.start,
                        self.prev_end(),
                        token.line,
                        token.column,
                    ),
                    kind: ExprKind::Group(Box::new(inner)),
                })
            }
            _ => Err(CompileError::parser(
                format!("Token inesperado: '{}'", token.lexeme),
                Some(Span::new(token.start, token.end, token.line, token.column)),
                vec![
                    "número".into(),
                    "texto".into(),
                    "identificador".into(),
                    "'('".into(),
                    "'['".into(),
                ],
            )),
        }
    }

    // ── Helper Methods ───────────────────────────────────────

    /// Peek at the current token without consuming it.
    fn peek(&self) -> Option<&TokenInfo> {
        self.tokens.get(self.pos)
    }

    /// Advance to the next token and return the consumed token.
    fn advance(&mut self) -> Option<TokenInfo> {
        if self.is_at_end() {
            None
        } else {
            let token = self.tokens[self.pos].clone();
            self.pos += 1;
            Some(token)
        }
    }

    /// Check if the current token matches the given type.
    fn check_type(&self, token_type: &str) -> bool {
        self.peek()
            .map(|t| t.token_type == token_type)
            .unwrap_or(false)
    }

    /// Check if the current token is an assignment operator.
    fn check_assign_op(&self) -> bool {
        self.peek()
            .map(|t| {
                matches!(
                    t.token_type.as_str(),
                    "Operator(=)" | "Operator(+=)" | "Operator(-=)"
                        | "Operator(*=)" | "Operator(/=)"
                )
            })
            .unwrap_or(false)
    }

    /// Expect a token of a specific type, returning an error if not found.
    fn expect_type(&mut self, token_type: &str, description: &str) -> Result<TokenInfo, CompileError> {
        if self.check_type(token_type) {
            Ok(self.advance().unwrap())
        } else {
            let span = Some(self.current_span());
            let found = self.peek()
                .map(|t| format!("'{}'", t.lexeme))
                .unwrap_or_else(|| "o fim do código".to_string());

            Err(CompileError::parser(
                format!("Esperado {}, mas foi encontrado {}", description, found),
                span,
                vec![description.to_string()],
            ))
        }
    }

    /// Expect an identifier token.
    fn expect_identifier(&mut self) -> Result<TokenInfo, CompileError> {
        if self.check_type("Identifier") {
            Ok(self.advance().unwrap())
        } else {
            let span = Some(self.current_span());
            let found = self.peek()
                .map(|t| format!("'{}'", t.lexeme))
                .unwrap_or_else(|| "o fim do código".to_string());

            Err(CompileError::parser(
                format!("Esperado um identificador, mas foi encontrado {}", found),
                span,
                vec!["identificador".to_string()],
            ))
        }
    }

    /// Check if we've consumed all tokens.
    fn is_at_end(&self) -> bool {
        self.pos >= self.tokens.len()
    }

    /// Missing tokens point to the actual end of the source, including whitespace.
    fn current_span(&self) -> Span {
        if let Some(token) = self.peek() {
            return Span::new(token.start, token.end, token.line, token.column);
        }
        let offset = self.source.len();
        let line = self.source.bytes().filter(|&b| b == b'\n').count() + 1;
        let last_line = self.source.rsplit('\n').next().unwrap_or("");
        Span::new(offset, offset, line, last_line.chars().count() + 1)
    }

    /// Get the end position of the previous token.
    fn prev_end(&self) -> usize {
        if self.pos > 0 {
            self.tokens[self.pos - 1].end
        } else {
            0
        }
    }

    /// Synchronize after an error by skipping to the next statement boundary.
    fn synchronize(&mut self) {
        while !self.is_at_end() {
            let token = self.peek().unwrap();
            match token.token_type.as_str() {
                "Keyword(var)" | "Keyword(const)" | "Keyword(if)" | "Keyword(while)"
                | "Keyword(for)" | "Keyword(fn)" | "Keyword(return)" | "Keyword(print)"
                | "Keyword(break)" | "Keyword(continue)" => return,
                "Delimiter(})" => return,
                _ => {
                    self.advance();
                }
            }
        }
    }
}

/// Convenience function to parse source code into an AST.
pub fn parse(tokens: Vec<TokenInfo>, source: &str) -> Result<Program, Vec<CompileError>> {
    let mut parser = Parser::new(tokens, source.to_string());
    parser.parse_program()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::lexer::tokenize;

    fn parse_source(source: &str) -> Result<Program, Vec<CompileError>> {
        let (tokens, _) = tokenize(source);
        parse(tokens, source)
    }

    #[test]
    fn test_var_decl() {
        let program = parse_source("var x = 10").unwrap();
        assert_eq!(program.statements.len(), 1);
        match &program.statements[0].kind {
            StmtKind::VarDecl { name, mutable, .. } => {
                assert_eq!(name, "x");
                assert!(*mutable);
            }
            _ => panic!("Expected VarDecl"),
        }
    }

    #[test]
    fn test_const_decl() {
        let program = parse_source("const pi = 3.14").unwrap();
        match &program.statements[0].kind {
            StmtKind::VarDecl { name, mutable, .. } => {
                assert_eq!(name, "pi");
                assert!(!*mutable);
            }
            _ => panic!("Expected VarDecl (const)"),
        }
    }

    #[test]
    fn test_binary_expression() {
        let program = parse_source("var x = 1 + 2 * 3").unwrap();
        match &program.statements[0].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => {
                // Should be 1 + (2 * 3) due to precedence
                match &expr.kind {
                    ExprKind::BinaryOp { op, .. } => {
                        assert_eq!(*op, BinaryOperator::Add);
                    }
                    _ => panic!("Expected BinaryOp"),
                }
            }
            _ => panic!("Expected VarDecl with initializer"),
        }
    }

    #[test]
    fn test_if_statement() {
        let source = r#"if x < 10 {
            print("small")
        }"#;
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::If { then_branch, else_branch, .. } => {
                assert!(!then_branch.is_empty());
                assert!(else_branch.is_none());
            }
            _ => panic!("Expected If"),
        }
    }

    #[test]
    fn test_if_else() {
        let source = r#"if x < 10 {
            print("small")
        } else {
            print("big")
        }"#;
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::If { else_branch, .. } => {
                assert!(else_branch.is_some());
            }
            _ => panic!("Expected If with else"),
        }
    }

    #[test]
    fn test_while_loop() {
        let source = "while x < 10 { x = x + 1 }";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::While { body, .. } => {
                assert_eq!(body.len(), 1);
            }
            _ => panic!("Expected While"),
        }
    }

    #[test]
    fn test_function_declaration() {
        let source = "fn add(a, b) { return a + b }";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::FnDecl { name, params, body } => {
                assert_eq!(name, "add");
                assert_eq!(params, &["a", "b"]);
                assert_eq!(body.len(), 1);
            }
            _ => panic!("Expected FnDecl"),
        }
    }

    #[test]
    fn test_function_call() {
        let source = "var result = add(1, 2)";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => {
                match &expr.kind {
                    ExprKind::Call { callee, args } => {
                        assert_eq!(callee, "add");
                        assert_eq!(args.len(), 2);
                    }
                    _ => panic!("Expected Call"),
                }
            }
            _ => panic!("Expected VarDecl"),
        }
    }

    #[test]
    fn test_print_statement() {
        let source = r#"print("hello")"#;
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::Print { .. } => {}
            _ => panic!("Expected Print"),
        }
    }

    #[test]
    fn test_assignment() {
        let source = "x = 42";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::Assignment { target, .. } => {
                assert_eq!(target, "x");
            }
            _ => panic!("Expected Assignment"),
        }
    }

    #[test]
    fn test_compound_assignment() {
        let source = "x += 5";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::Assignment { target, value } => {
                assert_eq!(target, "x");
                match &value.kind {
                    ExprKind::BinaryOp { op, .. } => {
                        assert_eq!(*op, BinaryOperator::Add);
                    }
                    _ => panic!("Expected desugared BinaryOp"),
                }
            }
            _ => panic!("Expected Assignment"),
        }
    }

    #[test]
    fn test_nested_expressions() {
        let source = "var x = (1 + 2) * 3";
        let program = parse_source(source).unwrap();
        match &program.statements[0].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => {
                match &expr.kind {
                    ExprKind::BinaryOp { op, left, .. } => {
                        assert_eq!(*op, BinaryOperator::Multiply);
                        match &left.kind {
                            ExprKind::Group(_) => {}
                            _ => panic!("Expected Group on left"),
                        }
                    }
                    _ => panic!("Expected BinaryOp"),
                }
            }
            _ => panic!("Expected VarDecl"),
        }
    }

    #[test]
    fn test_multiline_program() {
        let source = r#"
var x = 10
var y = 20
var sum = x + y
print(sum)
"#;
        let program = parse_source(source).unwrap();
        assert_eq!(program.statements.len(), 4);
    }

    #[test]
    fn test_error_recovery() {
        let source = "var = 10\nvar y = 20";
        let result = parse_source(source);
        // Should produce errors but potentially recover
        assert!(result.is_err());
    }

    #[test]
    fn test_read_expression() {
        let program = parse_source("var nome = read(\"Nome: \")\nvar n = read()").unwrap();
        match &program.statements[0].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => match &expr.kind {
                ExprKind::Read { prompt: Some(prompt) } => {
                    assert_eq!(prompt.kind, ExprKind::StringLiteral("Nome: ".into()));
                }
                other => panic!("Expected Read with prompt, got {other:?}"),
            },
            _ => panic!("Expected VarDecl"),
        }
        match &program.statements[1].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => {
                assert_eq!(expr.kind, ExprKind::Read { prompt: None });
            }
            _ => panic!("Expected VarDecl"),
        }
    }

    #[test]
    fn test_read_requires_parentheses() {
        assert!(parse_source("var x = read").is_err());
        assert!(parse_source("var x = read(1, 2)").is_err());
    }

    #[test]
    fn test_array_literals() {
        let program = parse_source("var v = [1, 2 + 3, \"a\"]\nvar e = []\nvar m = [[1, 2], [3, 4],]").unwrap();
        let init = |i: usize| match &program.statements[i].kind {
            StmtKind::VarDecl { initializer: Some(expr), .. } => expr.kind.clone(),
            _ => panic!("Expected VarDecl"),
        };
        assert!(matches!(init(0), ExprKind::ArrayLiteral(ref e) if e.len() == 3));
        assert_eq!(init(1), ExprKind::ArrayLiteral(vec![]));
        match init(2) {
            ExprKind::ArrayLiteral(rows) => {
                assert_eq!(rows.len(), 2);
                assert!(rows.iter().all(|r| matches!(&r.kind, ExprKind::ArrayLiteral(c) if c.len() == 2)));
            }
            other => panic!("Expected matrix, got {other:?}"),
        }
    }

    #[test]
    fn test_index_chain() {
        let program = parse_source("print(m[1][f(2)])").unwrap();
        match &program.statements[0].kind {
            StmtKind::Print { value } => match &value.kind {
                ExprKind::Index { target, index } => {
                    assert!(matches!(index.kind, ExprKind::Call { .. }));
                    assert!(matches!(target.kind, ExprKind::Index { .. }));
                    assert_eq!((value.span.start, value.span.end), (6, 16));
                }
                other => panic!("Expected Index, got {other:?}"),
            },
            _ => panic!("Expected Print"),
        }
    }

    #[test]
    fn test_index_assignment() {
        let program = parse_source("m[i][j] += 1\nv[0] = 5").unwrap();
        match &program.statements[0].kind {
            StmtKind::IndexAssignment { target, indices, value } => {
                assert_eq!(target, "m");
                assert_eq!(indices.len(), 2);
                assert!(matches!(&value.kind, ExprKind::BinaryOp { op: BinaryOperator::Add, left, .. }
                    if matches!(left.kind, ExprKind::Index { .. })));
            }
            other => panic!("Expected IndexAssignment, got {other:?}"),
        }
        assert!(matches!(&program.statements[1].kind, StmtKind::IndexAssignment { indices, .. } if indices.len() == 1));
    }

    #[test]
    fn test_invalid_assignment_targets() {
        for source in ["f(1) = 2", "[1, 2][0] = 3", "(x) = 1", "x + 1 = 2"] {
            let errors = parse_source(source).unwrap_err();
            assert!(errors[0].to_string().contains("Não é possível atribuir"), "{source}: {errors:?}");
        }
        assert!(parse_source("var v = [1, 2").is_err());
        assert!(parse_source("print(v[])").is_err());
    }

    #[test]
    fn test_optional_semicolons() {
        let source = "var x = 10; var y = 20;;; print(x);";
        let program = parse_source(source).unwrap();
        assert_eq!(program.statements.len(), 3);
    }
}
