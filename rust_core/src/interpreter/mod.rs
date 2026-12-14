//! # Luminthor Engine — Tree-Walking Interpreter
//!
//! Executes AST nodes directly, producing an execution trace that
//! captures the complete state at each step for didactic visualization.
//!
//! The interpreter supports:
//! - Variables (mutable and immutable)
//! - Arithmetic, comparison, and logical operators
//! - If/else conditionals
//! - While and for loops
//! - Functions with lexical scoping
//! - Print output and keyboard input (`read`)
//! - Vectors and matrices (vectors of vectors) with value semantics
//! - Break/continue control flow
//! - Step-by-step execution with full state snapshots

pub mod environment;

use std::collections::{HashMap, VecDeque};

use environment::{Environment, ScopeSnapshot, Value};
use crate::ast::*;
use crate::errors::CompileError;
use serde::{Deserialize, Serialize};

/// A single step in the execution trace.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ExecutionStep {
    /// Line number being executed (1-indexed)
    pub line: usize,
    /// Column number (1-indexed)
    pub column: usize,
    /// What action was performed
    pub action: String,
    /// Description of the action for UI display
    pub description: String,
    /// All variables and their values at this point
    pub variables: HashMap<String, Value>,
    /// Variables grouped by scope, preserving shadowed names.
    pub scopes: Vec<ScopeSnapshot>,
    /// Current scope depth
    pub scope_depth: usize,
    /// Current call stack (function names)
    pub call_stack: Vec<String>,
    /// Any output produced at this step
    pub output: Option<String>,
}

/// Result of interpreting a program.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct InterpreterResult {
    /// Captured standard output
    pub output: String,
    /// All execution steps for visualization
    pub execution_trace: Vec<ExecutionStep>,
    /// Final memory state
    pub memory_state: HashMap<String, Value>,
    /// Errors encountered during execution
    pub errors: Vec<CompileError>,
    /// Execution stopped at a `read` with no input left to consume.
    /// Running again with one more input line continues from this point.
    pub awaiting_input: bool,
}

/// Most elements a vector may hold, counting the elements of nested vectors.
/// Every trace step copies the variables, so large vectors would exhaust the
/// memory of a phone long before the step limit.
pub const MAX_VECTOR_ELEMENTS: usize = 1_000;

/// Most levels of vectors inside vectors (a matrix uses 2).
pub const MAX_VECTOR_DEPTH: usize = 16;

/// Number of elements in `value` at every level, and how deeply it nests.
fn vector_size(value: &Value) -> (usize, usize) {
    match value {
        Value::Array(items) => items.iter().fold((items.len(), 1), |(count, depth), item| {
            let (c, d) = vector_size(item);
            (count + c, depth.max(d + 1))
        }),
        _ => (0, 0),
    }
}

/// Control flow signals for break/continue/return.
enum ControlFlow {
    None,
    Break,
    Continue,
    Return(Value),
}

/// The tree-walking interpreter.
pub struct Interpreter {
    env: Environment,
    output: Vec<String>,
    trace: Vec<ExecutionStep>,
    call_stack: Vec<String>,
    /// Store function bodies for later invocation
    functions: HashMap<String, (Vec<String>, Vec<Stmt>)>,
    /// Maximum number of execution steps (prevents infinite loops)
    max_steps: usize,
    step_count: usize,
    /// Lines the user typed, consumed in order by `read`
    input: VecDeque<String>,
    /// Set when a `read` found no input left; the run stops without an error
    awaiting_input: bool,
}

impl Interpreter {
    pub fn new() -> Self {
        Self {
            env: Environment::new(),
            output: Vec::new(),
            trace: Vec::new(),
            call_stack: vec!["<main>".to_string()],
            functions: HashMap::new(),
            max_steps: 10_000,
            step_count: 0,
            input: VecDeque::new(),
            awaiting_input: false,
        }
    }

    /// Provide the lines `read` will consume, in order.
    pub fn with_input(mut self, input: Vec<String>) -> Self {
        self.input = input.into();
        self
    }

    /// Set the maximum number of execution steps.
    pub fn with_max_steps(mut self, max: usize) -> Self {
        self.max_steps = max;
        self
    }

    /// Interpret a complete program.
    pub fn interpret(&mut self, program: &Program) -> InterpreterResult {
        let mut errors = Vec::new();

        // First pass: register all function declarations
        for stmt in &program.statements {
            if let StmtKind::FnDecl { name, params, body } = &stmt.kind {
                self.functions
                    .insert(name.clone(), (params.clone(), body.clone()));
            }
        }

        // Second pass: execute statements
        for stmt in &program.statements {
            if let StmtKind::FnDecl { .. } = &stmt.kind {
                continue; // Already registered
            }

            match self.execute_stmt(stmt) {
                Ok(ControlFlow::None) => {}
                Ok(ControlFlow::Return(_)) => {
                    errors.push(CompileError::runtime(
                        "Não é possível usar 'return' fora de uma função",
                        Some(stmt.span.clone()),
                        self.call_stack.clone(),
                    ));
                    break;
                }
                Ok(ControlFlow::Break) => {
                    errors.push(CompileError::runtime(
                        "Não é possível usar 'break' fora de uma repetição",
                        Some(stmt.span.clone()),
                        self.call_stack.clone(),
                    ));
                    break;
                }
                Ok(ControlFlow::Continue) => {
                    errors.push(CompileError::runtime(
                        "Não é possível usar 'continue' fora de uma repetição",
                        Some(stmt.span.clone()),
                        self.call_stack.clone(),
                    ));
                    break;
                }
                Err(e) => {
                    // Waiting for the keyboard is a pause, not a failure.
                    if !self.awaiting_input {
                        errors.push(e);
                    }
                    break;
                }
            }
        }

        InterpreterResult {
            output: self.output.join(""),
            execution_trace: self.trace.clone(),
            memory_state: self.env.snapshot_all(),
            errors,
            awaiting_input: self.awaiting_input,
        }
    }

    /// Record an execution step for the trace.
    fn record_step(&mut self, span: &Span, action: &str, description: &str) {
        self.step_count += 1;
        self.trace.push(ExecutionStep {
            line: span.line,
            column: span.column,
            action: action.to_string(),
            description: description.to_string(),
            variables: self.env.snapshot_all(),
            scopes: self.env.snapshot_by_scope(),
            scope_depth: self.env.depth(),
            call_stack: self.call_stack.clone(),
            output: None,
        });
    }

    /// Check if we've exceeded the step limit.
    fn check_step_limit(&self, span: &Span) -> Result<(), CompileError> {
        if self.step_count >= self.max_steps {
            Err(CompileError::runtime(
                format!(
                    "Limite de execução atingido ({} passos). Verifique se há uma repetição infinita.",
                    self.max_steps
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            ))
        } else {
            Ok(())
        }
    }

    // ── Statement Execution ─────────────────────────────────

    fn execute_stmt(&mut self, stmt: &Stmt) -> Result<ControlFlow, CompileError> {
        self.check_step_limit(&stmt.span)?;

        match &stmt.kind {
            StmtKind::VarDecl {
                name,
                initializer,
                mutable: _,
            } => {
                let value = if let Some(expr) = initializer {
                    self.eval_expr(expr)?
                } else {
                    Value::Null
                };

                let description = format!("Declarar variável '{}' = {}", name, value.display());
                self.env.define(name.clone(), value);
                self.record_step(
                    &stmt.span,
                    "var_decl",
                    &description,
                );
                Ok(ControlFlow::None)
            }

            StmtKind::Assignment { target, value } => {
                let val = self.eval_expr(value)?;

                if !self.env.assign(target, val.clone()) {
                    return Err(CompileError::runtime(
                        format!("A variável '{}' não foi declarada", target),
                        Some(stmt.span.clone()),
                        self.call_stack.clone(),
                    ));
                }

                self.record_step(
                    &stmt.span,
                    "assignment",
                    &format!("Atribuir '{}' = {}", target, val.display()),
                );

                Ok(ControlFlow::None)
            }

            StmtKind::IndexAssignment { target, indices, value } => {
                let mut positions = Vec::with_capacity(indices.len());
                for index in indices {
                    positions.push((self.eval_expr(index)?, index.span.clone()));
                }
                let val = self.eval_expr(value)?;

                let mut container = self.env.get(target).cloned().ok_or_else(|| {
                    CompileError::runtime(
                        format!("A variável '{}' não foi declarada", target),
                        Some(stmt.span.clone()),
                        self.call_stack.clone(),
                    )
                })?;
                self.store_element(&mut container, &positions, val.clone())?;
                self.check_vector_size(&container, &stmt.span)?;
                self.env.assign(target, container);

                let path: String = positions
                    .iter()
                    .map(|(index, _)| format!("[{}]", index.display()))
                    .collect();
                self.record_step(
                    &stmt.span,
                    "index_assignment",
                    &format!("Atribuir '{}{}' = {}", target, path, val.display()),
                );

                Ok(ControlFlow::None)
            }

            StmtKind::If {
                condition,
                then_branch,
                else_branch,
            } => {
                let cond_val = self.eval_expr(condition)?;
                let is_true = cond_val.is_truthy();

                self.record_step(
                    &stmt.span,
                    "if_eval",
                    &format!(
                        "Avaliar condição de if: {} → {}",
                        cond_val.display(),
                        if is_true { "verdadeira (executar bloco)" } else { "falsa (pular bloco)" }
                    ),
                );

                if is_true {
                    self.env.push_scope(false);
                    let result = self.execute_block(then_branch)?;
                    self.env.pop_scope();
                    if !matches!(result, ControlFlow::None) {
                        return Ok(result);
                    }
                } else if let Some(else_stmts) = else_branch {
                    self.env.push_scope(false);
                    let result = self.execute_block(else_stmts)?;
                    self.env.pop_scope();
                    if !matches!(result, ControlFlow::None) {
                        return Ok(result);
                    }
                }

                Ok(ControlFlow::None)
            }

            StmtKind::While { condition, body } => {
                loop {
                    self.check_step_limit(&stmt.span)?;
                    let cond_val = self.eval_expr(condition)?;
                    let is_true = cond_val.is_truthy();

                    self.record_step(
                        &stmt.span,
                        "while_check",
                        &format!(
                            "Condição de while: {} → {}",
                            cond_val.display(),
                            if is_true { "repetir" } else { "sair" }
                        ),
                    );

                    if !is_true {
                        break;
                    }

                    self.env.push_scope(false);
                    let result = self.execute_block(body)?;
                    self.env.pop_scope();

                    match result {
                        ControlFlow::Break => break,
                        ControlFlow::Continue => continue,
                        ControlFlow::Return(v) => return Ok(ControlFlow::Return(v)),
                        ControlFlow::None => {}
                    }
                }

                Ok(ControlFlow::None)
            }

            StmtKind::For {
                variable,
                iterable,
                body,
            } => {
                // For now, support range expressions
                let iter_val = self.eval_expr(iterable)?;

                match iter_val {
                    Value::Int(end) => {
                        // Simple range: for x in N → iterates 0..N
                        for i in 0..end {
                            self.check_step_limit(&stmt.span)?;

                            self.env.push_scope(false);
                            self.env.define(variable.clone(), Value::Int(i));

                            self.record_step(
                                &stmt.span,
                                "for_iter",
                                &format!("Repetição for: {} = {}", variable, i),
                            );

                            let result = self.execute_block(body)?;
                            self.env.pop_scope();

                            match result {
                                ControlFlow::Break => break,
                                ControlFlow::Continue => continue,
                                ControlFlow::Return(v) => return Ok(ControlFlow::Return(v)),
                                ControlFlow::None => {}
                            }
                        }
                    }
                    Value::Array(items) => {
                        // Iterates over a copy: changing the vector inside the
                        // loop does not change the elements visited.
                        for item in items {
                            self.check_step_limit(&stmt.span)?;

                            self.env.push_scope(false);
                            let description = format!("Repetição for: {} = {}", variable, item.display());
                            self.env.define(variable.clone(), item);
                            self.record_step(&stmt.span, "for_iter", &description);

                            let result = self.execute_block(body)?;
                            self.env.pop_scope();

                            match result {
                                ControlFlow::Break => break,
                                ControlFlow::Continue => continue,
                                ControlFlow::Return(v) => return Ok(ControlFlow::Return(v)),
                                ControlFlow::None => {}
                            }
                        }
                    }
                    _ => {
                        return Err(CompileError::runtime(
                            format!("Não é possível iterar sobre um valor do tipo {}", iter_val.type_name()),
                            Some(stmt.span.clone()),
                            self.call_stack.clone(),
                        ));
                    }
                }

                Ok(ControlFlow::None)
            }

            StmtKind::FnDecl { name, params, body } => {
                // Register function (may already be registered in first pass)
                self.functions
                    .insert(name.clone(), (params.clone(), body.clone()));

                self.record_step(
                    &stmt.span,
                    "fn_decl",
                    &format!("Definir função '{}({})'", name, params.join(", ")),
                );

                Ok(ControlFlow::None)
            }

            StmtKind::Return { value } => {
                let val = if let Some(expr) = value {
                    self.eval_expr(expr)?
                } else {
                    Value::Null
                };

                self.record_step(
                    &stmt.span,
                    "return",
                    &format!("Retornar {}", val.display()),
                );

                Ok(ControlFlow::Return(val))
            }

            StmtKind::Print { value } => {
                let val = self.eval_expr(value)?;
                let output_str = format!("{}\n", val.display());

                self.output.push(output_str.clone());

                // Record step with output
                self.step_count += 1;
                self.trace.push(ExecutionStep {
                    line: stmt.span.line,
                    column: stmt.span.column,
                    action: "print".to_string(),
                    description: format!("Imprimir: {}", val.display()),
                    variables: self.env.snapshot_all(),
                    scopes: self.env.snapshot_by_scope(),
                    scope_depth: self.env.depth(),
                    call_stack: self.call_stack.clone(),
                    output: Some(output_str),
                });

                Ok(ControlFlow::None)
            }

            StmtKind::Break => {
                self.record_step(&stmt.span, "break", "Sair da repetição");
                Ok(ControlFlow::Break)
            }

            StmtKind::Continue => {
                self.record_step(&stmt.span, "continue", "Avançar para a próxima iteração");
                Ok(ControlFlow::Continue)
            }

            StmtKind::Block { statements } => {
                self.env.push_scope(false);
                let result = self.execute_block(statements)?;
                self.env.pop_scope();
                Ok(result)
            }

            StmtKind::ExprStmt { expr } => {
                self.eval_expr(expr)?;
                Ok(ControlFlow::None)
            }
        }
    }

    fn execute_block(&mut self, statements: &[Stmt]) -> Result<ControlFlow, CompileError> {
        for stmt in statements {
            let result = self.execute_stmt(stmt)?;
            if !matches!(result, ControlFlow::None) {
                return Ok(result);
            }
        }
        Ok(ControlFlow::None)
    }

    // ── Expression Evaluation ─────────────────────────────────

    fn eval_expr(&mut self, expr: &Expr) -> Result<Value, CompileError> {
        match &expr.kind {
            ExprKind::IntLiteral(v) => Ok(Value::Int(*v)),
            ExprKind::FloatLiteral(v) => Ok(Value::Float(*v)),
            ExprKind::StringLiteral(v) => Ok(Value::String(v.clone())),
            ExprKind::BoolLiteral(v) => Ok(Value::Bool(*v)),
            ExprKind::NullLiteral => Ok(Value::Null),

            ExprKind::Identifier(name) => {
                self.env.get(name).cloned().ok_or_else(|| {
                    CompileError::runtime(
                        format!("A variável '{}' não foi declarada", name),
                        Some(expr.span.clone()),
                        self.call_stack.clone(),
                    )
                })
            }

            ExprKind::BinaryOp { left, op, right } => {
                let lval = self.eval_expr(left)?;
                let rval = self.eval_expr(right)?;
                self.eval_binary_op(&lval, op, &rval, &expr.span)
            }

            ExprKind::UnaryOp { op, operand } => {
                let val = self.eval_expr(operand)?;
                self.eval_unary_op(op, &val, &expr.span)
            }

            ExprKind::Call { callee, args } => {
                let arg_values: Vec<Value> = args
                    .iter()
                    .map(|a| self.eval_expr(a))
                    .collect::<Result<Vec<_>, _>>()?;

                self.call_function(callee, &arg_values, &expr.span)
            }

            ExprKind::Group(inner) => self.eval_expr(inner),

            ExprKind::ArrayLiteral(elements) => {
                let items = elements
                    .iter()
                    .map(|e| self.eval_expr(e))
                    .collect::<Result<Vec<_>, _>>()?;
                let vector = Value::Array(items);
                self.check_vector_size(&vector, &expr.span)?;
                Ok(vector)
            }

            ExprKind::Index { target, index } => {
                let container = self.eval_expr(target)?;
                let position = self.eval_expr(index)?;
                let items = self.as_vector(&container, &target.span)?;
                let i = self.vector_position(items.len(), &position, &index.span)?;
                Ok(items[i].clone())
            }

            ExprKind::Read { prompt } => self.read_input(prompt.as_deref(), &expr.span),

            ExprKind::Range { start: _, end } => {
                // Range expressions evaluated lazily during for-loop
                // For now, return the end value (simple range 0..N)
                self.eval_expr(end)
            }
        }
    }

    // ── Vectors ──────────────────────────────────────────────

    /// The elements of `value`, or an error when it is not a vector.
    fn as_vector<'a>(&self, value: &'a Value, span: &Span) -> Result<&'a Vec<Value>, CompileError> {
        match value {
            Value::Array(items) => Ok(items),
            other => Err(CompileError::runtime(
                format!(
                    "Não é possível usar índice em um valor do tipo {}; somente vetores têm elementos",
                    other.type_name()
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            )),
        }
    }

    /// Checks that `index` is an integer between 0 and `len - 1`.
    fn vector_position(&self, len: usize, index: &Value, span: &Span) -> Result<usize, CompileError> {
        let error = |message: String| CompileError::runtime(message, Some(span.clone()), self.call_stack.clone());
        let Value::Int(i) = index else {
            return Err(error(format!(
                "O índice de um vetor deve ser um inteiro, mas é do tipo {}",
                index.type_name()
            )));
        };
        match usize::try_from(*i) {
            Ok(position) if position < len => Ok(position),
            _ if len == 0 => Err(error(format!("Índice {} fora dos limites: o vetor está vazio", i))),
            _ => Err(error(format!(
                "Índice {} fora dos limites: o vetor tem {} elemento(s), com índices de 0 a {}",
                i,
                len,
                len - 1
            ))),
        }
    }

    /// Replaces the element at `positions` (outermost first) inside `container`.
    fn store_element(
        &self,
        container: &mut Value,
        positions: &[(Value, Span)],
        value: Value,
    ) -> Result<(), CompileError> {
        let Some(((index, span), rest)) = positions.split_first() else {
            *container = value;
            return Ok(());
        };
        let len = self.as_vector(container, span)?.len();
        let position = self.vector_position(len, index, span)?;
        let Value::Array(items) = container else { unreachable!() };
        self.store_element(&mut items[position], rest, value)
    }

    /// Keeps vectors within [`MAX_VECTOR_ELEMENTS`] and [`MAX_VECTOR_DEPTH`].
    fn check_vector_size(&self, value: &Value, span: &Span) -> Result<(), CompileError> {
        let (count, depth) = vector_size(value);
        self.check_vector_count(count, span)?;
        if depth > MAX_VECTOR_DEPTH {
            return Err(CompileError::runtime(
                format!(
                    "Vetores dentro de vetores passaram do limite de {} níveis (uma matriz usa 2)",
                    MAX_VECTOR_DEPTH
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            ));
        }
        Ok(())
    }

    fn check_vector_count(&self, count: usize, span: &Span) -> Result<(), CompileError> {
        if count > MAX_VECTOR_ELEMENTS {
            return Err(CompileError::runtime(
                format!(
                    "O vetor ficaria com {} elementos, acima do limite de {} (somando os elementos de todos os níveis)",
                    count, MAX_VECTOR_ELEMENTS
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            ));
        }
        Ok(())
    }

    /// `vetor * n`: the elements of `items`, `n` times in a row.
    fn repeat_vector(&self, items: &[Value], times: i64, span: &Span) -> Result<Value, CompileError> {
        let Ok(times) = usize::try_from(times) else {
            return Err(CompileError::runtime(
                format!("Não é possível repetir um vetor {} vezes; use um número a partir de 0", times),
                Some(span.clone()),
                self.call_stack.clone(),
            ));
        };
        let count: usize = items.iter().map(|item| 1 + vector_size(item).0).sum();
        self.check_vector_count(count.saturating_mul(times), span)?;
        let repeated = items.iter().cycle().take(items.len() * times).cloned().collect();
        Ok(Value::Array(repeated))
    }

    /// `==` between vectors: same length and every pair of elements equal.
    fn vectors_equal(&self, a: &[Value], b: &[Value], span: &Span) -> Result<bool, CompileError> {
        if a.len() != b.len() {
            return Ok(false);
        }
        for (x, y) in a.iter().zip(b) {
            if !self.eval_binary_op(x, &BinaryOperator::Equal, y, span)?.is_truthy() {
                return Ok(false);
            }
        }
        Ok(true)
    }

    /// Functions every program can call; a declared function of the same
    /// name takes precedence.
    fn call_builtin(&self, name: &str, args: &[Value], span: &Span) -> Option<Result<Value, CompileError>> {
        match name {
            "len" => Some(match args {
                [Value::Array(items)] => Ok(Value::Int(items.len() as i64)),
                [Value::String(text)] => Ok(Value::Int(text.chars().count() as i64)),
                [other] => Err(CompileError::runtime(
                    format!("len espera um vetor ou um texto, mas recebeu um valor do tipo {}", other.type_name()),
                    Some(span.clone()),
                    self.call_stack.clone(),
                )),
                _ => Err(CompileError::runtime(
                    format!("A função 'len' espera 1 argumento(s), mas recebeu {}", args.len()),
                    Some(span.clone()),
                    self.call_stack.clone(),
                )),
            }),
            _ => None,
        }
    }

    /// Shows the prompt, then takes the next input line. The typed text is
    /// echoed so the console reads like a terminal session.
    fn read_input(&mut self, prompt: Option<&Expr>, span: &Span) -> Result<Value, CompileError> {
        let prompt = match prompt {
            Some(expr) => self.eval_expr(expr)?.display(),
            None => String::new(),
        };

        let Some(line) = self.input.pop_front() else {
            self.output.push(prompt);
            self.awaiting_input = true;
            return Err(CompileError::runtime(
                "O programa está aguardando uma entrada",
                Some(span.clone()),
                self.call_stack.clone(),
            ));
        };

        let value = Value::from_input(&line);
        let echo = format!("{}{}\n", prompt, line.trim_end_matches(['\r', '\n']));
        self.output.push(echo.clone());

        self.step_count += 1;
        self.trace.push(ExecutionStep {
            line: span.line,
            column: span.column,
            action: "read".to_string(),
            description: format!("Ler entrada: {} ({})", value.display(), value.type_name()),
            variables: self.env.snapshot_all(),
            scopes: self.env.snapshot_by_scope(),
            scope_depth: self.env.depth(),
            call_stack: self.call_stack.clone(),
            output: Some(echo),
        });

        Ok(value)
    }

    fn eval_binary_op(
        &self,
        left: &Value,
        op: &BinaryOperator,
        right: &Value,
        span: &Span,
    ) -> Result<Value, CompileError> {
        match (left, op, right) {
            // Vectors
            (Value::Array(a), BinaryOperator::Add, Value::Array(b)) => {
                let joined = Value::Array(a.iter().chain(b).cloned().collect());
                self.check_vector_size(&joined, span)?;
                Ok(joined)
            }
            (Value::Array(items), BinaryOperator::Multiply, Value::Int(n))
            | (Value::Int(n), BinaryOperator::Multiply, Value::Array(items)) => {
                self.repeat_vector(items, *n, span)
            }
            (Value::Array(a), BinaryOperator::Equal, Value::Array(b)) => {
                Ok(Value::Bool(self.vectors_equal(a, b, span)?))
            }
            (Value::Array(a), BinaryOperator::NotEqual, Value::Array(b)) => {
                Ok(Value::Bool(!self.vectors_equal(a, b, span)?))
            }

            // Integer arithmetic
            (Value::Int(a), BinaryOperator::Add, Value::Int(b)) => Ok(Value::Int(a + b)),
            (Value::Int(a), BinaryOperator::Subtract, Value::Int(b)) => Ok(Value::Int(a - b)),
            (Value::Int(a), BinaryOperator::Multiply, Value::Int(b)) => Ok(Value::Int(a * b)),
            (Value::Int(a), BinaryOperator::Divide, Value::Int(b)) => {
                if *b == 0 {
                    Err(CompileError::runtime(
                        "Divisão por zero",
                        Some(span.clone()),
                        self.call_stack.clone(),
                    ))
                } else {
                    Ok(Value::Int(a / b))
                }
            }
            (Value::Int(a), BinaryOperator::Modulo, Value::Int(b)) => {
                if *b == 0 {
                    Err(CompileError::runtime(
                        "Resto da divisão por zero",
                        Some(span.clone()),
                        self.call_stack.clone(),
                    ))
                } else {
                    Ok(Value::Int(a % b))
                }
            }

            // Float arithmetic
            (Value::Float(a), BinaryOperator::Add, Value::Float(b)) => Ok(Value::Float(a + b)),
            (Value::Float(a), BinaryOperator::Subtract, Value::Float(b)) => Ok(Value::Float(a - b)),
            (Value::Float(a), BinaryOperator::Multiply, Value::Float(b)) => Ok(Value::Float(a * b)),
            (Value::Float(a), BinaryOperator::Divide, Value::Float(b)) => {
                if *b == 0.0 {
                    Err(CompileError::runtime(
                        "Divisão por zero",
                        Some(span.clone()),
                        self.call_stack.clone(),
                    ))
                } else {
                    Ok(Value::Float(a / b))
                }
            }

            // Mixed int/float arithmetic (promote to float)
            (Value::Int(a), BinaryOperator::Add, Value::Float(b)) => Ok(Value::Float(*a as f64 + b)),
            (Value::Float(a), BinaryOperator::Add, Value::Int(b)) => Ok(Value::Float(a + *b as f64)),
            (Value::Int(a), BinaryOperator::Subtract, Value::Float(b)) => Ok(Value::Float(*a as f64 - b)),
            (Value::Float(a), BinaryOperator::Subtract, Value::Int(b)) => Ok(Value::Float(a - *b as f64)),
            (Value::Int(a), BinaryOperator::Multiply, Value::Float(b)) => Ok(Value::Float(*a as f64 * b)),
            (Value::Float(a), BinaryOperator::Multiply, Value::Int(b)) => Ok(Value::Float(a * *b as f64)),
            (Value::Int(a), BinaryOperator::Divide, Value::Float(b)) => {
                if *b == 0.0 {
                    Err(CompileError::runtime("Divisão por zero", Some(span.clone()), self.call_stack.clone()))
                } else {
                    Ok(Value::Float(*a as f64 / b))
                }
            }
            (Value::Float(a), BinaryOperator::Divide, Value::Int(b)) => {
                if *b == 0 {
                    Err(CompileError::runtime("Divisão por zero", Some(span.clone()), self.call_stack.clone()))
                } else {
                    Ok(Value::Float(a / *b as f64))
                }
            }

            // String concatenation
            (Value::String(a), BinaryOperator::Add, Value::String(b)) => {
                Ok(Value::String(format!("{}{}", a, b)))
            }
            (Value::String(a), BinaryOperator::Add, other) => {
                Ok(Value::String(format!("{}{}", a, other.display())))
            }
            (other, BinaryOperator::Add, Value::String(b)) => {
                Ok(Value::String(format!("{}{}", other.display(), b)))
            }

            // Integer comparisons
            (Value::Int(a), BinaryOperator::Equal, Value::Int(b)) => Ok(Value::Bool(a == b)),
            (Value::Int(a), BinaryOperator::NotEqual, Value::Int(b)) => Ok(Value::Bool(a != b)),
            (Value::Int(a), BinaryOperator::Less, Value::Int(b)) => Ok(Value::Bool(a < b)),
            (Value::Int(a), BinaryOperator::Greater, Value::Int(b)) => Ok(Value::Bool(a > b)),
            (Value::Int(a), BinaryOperator::LessEqual, Value::Int(b)) => Ok(Value::Bool(a <= b)),
            (Value::Int(a), BinaryOperator::GreaterEqual, Value::Int(b)) => Ok(Value::Bool(a >= b)),

            // Float comparisons
            (Value::Float(a), BinaryOperator::Equal, Value::Float(b)) => Ok(Value::Bool(a == b)),
            (Value::Float(a), BinaryOperator::NotEqual, Value::Float(b)) => Ok(Value::Bool(a != b)),
            (Value::Float(a), BinaryOperator::Less, Value::Float(b)) => Ok(Value::Bool(a < b)),
            (Value::Float(a), BinaryOperator::Greater, Value::Float(b)) => Ok(Value::Bool(a > b)),
            (Value::Float(a), BinaryOperator::LessEqual, Value::Float(b)) => Ok(Value::Bool(a <= b)),
            (Value::Float(a), BinaryOperator::GreaterEqual, Value::Float(b)) => Ok(Value::Bool(a >= b)),

            // Mixed comparisons
            (Value::Int(a), BinaryOperator::Less, Value::Float(b)) => Ok(Value::Bool((*a as f64) < *b)),
            (Value::Float(a), BinaryOperator::Less, Value::Int(b)) => Ok(Value::Bool(*a < *b as f64)),
            (Value::Int(a), BinaryOperator::Greater, Value::Float(b)) => Ok(Value::Bool((*a as f64) > *b)),
            (Value::Float(a), BinaryOperator::Greater, Value::Int(b)) => Ok(Value::Bool(*a > *b as f64)),
            (Value::Int(a), BinaryOperator::LessEqual, Value::Float(b)) => Ok(Value::Bool((*a as f64) <= *b)),
            (Value::Float(a), BinaryOperator::LessEqual, Value::Int(b)) => Ok(Value::Bool(*a <= *b as f64)),
            (Value::Int(a), BinaryOperator::GreaterEqual, Value::Float(b)) => Ok(Value::Bool((*a as f64) >= *b)),
            (Value::Float(a), BinaryOperator::GreaterEqual, Value::Int(b)) => Ok(Value::Bool(*a >= *b as f64)),
            (Value::Int(a), BinaryOperator::Equal, Value::Float(b)) => Ok(Value::Bool((*a as f64) == *b)),
            (Value::Float(a), BinaryOperator::Equal, Value::Int(b)) => Ok(Value::Bool(*a == *b as f64)),
            (Value::Int(a), BinaryOperator::NotEqual, Value::Float(b)) => Ok(Value::Bool((*a as f64) != *b)),
            (Value::Float(a), BinaryOperator::NotEqual, Value::Int(b)) => Ok(Value::Bool(*a != *b as f64)),

            // String comparisons
            (Value::String(a), BinaryOperator::Equal, Value::String(b)) => Ok(Value::Bool(a == b)),
            (Value::String(a), BinaryOperator::NotEqual, Value::String(b)) => Ok(Value::Bool(a != b)),

            // Boolean comparisons
            (Value::Bool(a), BinaryOperator::Equal, Value::Bool(b)) => Ok(Value::Bool(a == b)),
            (Value::Bool(a), BinaryOperator::NotEqual, Value::Bool(b)) => Ok(Value::Bool(a != b)),

            // Logical operators
            (l, BinaryOperator::And, r) => Ok(Value::Bool(l.is_truthy() && r.is_truthy())),
            (l, BinaryOperator::Or, r) => Ok(Value::Bool(l.is_truthy() || r.is_truthy())),

            // Null equality
            (Value::Null, BinaryOperator::Equal, Value::Null) => Ok(Value::Bool(true)),
            (Value::Null, BinaryOperator::NotEqual, Value::Null) => Ok(Value::Bool(false)),
            (_, BinaryOperator::Equal, Value::Null) => Ok(Value::Bool(false)),
            (Value::Null, BinaryOperator::Equal, _) => Ok(Value::Bool(false)),
            (_, BinaryOperator::NotEqual, Value::Null) => Ok(Value::Bool(true)),
            (Value::Null, BinaryOperator::NotEqual, _) => Ok(Value::Bool(true)),

            _ => Err(CompileError::runtime(
                format!(
                    "Não é possível aplicar o operador '{}' aos tipos {} e {}",
                    op.symbol(),
                    left.type_name(),
                    right.type_name()
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            )),
        }
    }

    fn eval_unary_op(
        &self,
        op: &UnaryOperator,
        val: &Value,
        span: &Span,
    ) -> Result<Value, CompileError> {
        match (op, val) {
            (UnaryOperator::Negate, Value::Int(v)) => Ok(Value::Int(-v)),
            (UnaryOperator::Negate, Value::Float(v)) => Ok(Value::Float(-v)),
            (UnaryOperator::Not, v) => Ok(Value::Bool(!v.is_truthy())),
            _ => Err(CompileError::runtime(
                format!(
                    "Não é possível aplicar o operador '{}' ao tipo {}",
                    op.symbol(),
                    val.type_name()
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            )),
        }
    }

    fn call_function(
        &mut self,
        name: &str,
        args: &[Value],
        span: &Span,
    ) -> Result<Value, CompileError> {
        if !self.functions.contains_key(name) {
            if let Some(result) = self.call_builtin(name, args, span) {
                return result;
            }
        }

        // Look up the function
        let (params, body) = self.functions.get(name).cloned().ok_or_else(|| {
            CompileError::runtime(
                format!("A função '{}' não foi declarada", name),
                Some(span.clone()),
                self.call_stack.clone(),
            )
        })?;

        // Check arity
        if args.len() != params.len() {
            return Err(CompileError::runtime(
                format!(
                    "A função '{}' espera {} argumento(s), mas recebeu {}",
                    name,
                    params.len(),
                    args.len()
                ),
                Some(span.clone()),
                self.call_stack.clone(),
            ));
        }

        // Push function scope
        self.call_stack.push(name.to_string());
        self.env.push_scope(true);

        // Bind parameters
        for (param, arg) in params.iter().zip(args.iter()) {
            self.env.define(param.clone(), arg.clone());
        }

        self.record_step(
            span,
            "fn_call",
            &format!(
                "Chamar {}({})",
                name,
                args.iter()
                    .map(|a| a.display())
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
        );

        // Execute function body
        let result = self.execute_block(&body);

        // Pop function scope
        self.env.pop_scope();
        self.call_stack.pop();

        match result {
            Ok(ControlFlow::Return(val)) => Ok(val),
            Ok(ControlFlow::None) => Ok(Value::Null),
            Ok(ControlFlow::Break) => Err(CompileError::runtime(
                "Não é possível propagar 'break' para fora de uma função",
                Some(span.clone()),
                self.call_stack.clone(),
            )),
            Ok(ControlFlow::Continue) => Err(CompileError::runtime(
                "Não é possível propagar 'continue' para fora de uma função",
                Some(span.clone()),
                self.call_stack.clone(),
            )),
            Err(e) => Err(e),
        }
    }
}

impl Default for Interpreter {
    fn default() -> Self {
        Self::new()
    }
}

/// Convenience function to interpret source code from the pipeline.
pub fn interpret(program: &Program) -> InterpreterResult {
    interpret_with_input(program, Vec::new())
}

/// Interpret a program, feeding `input` to its `read` expressions in order.
pub fn interpret_with_input(program: &Program, input: Vec<String>) -> InterpreterResult {
    let mut interpreter = Interpreter::new().with_input(input);
    interpreter.interpret(program)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::lexer::tokenize;
    use crate::parser::parse;

    fn run(source: &str) -> InterpreterResult {
        let (tokens, _) = tokenize(source);
        let program = parse(tokens, source).expect("Parse failed");
        let mut interpreter = Interpreter::new();
        interpreter.interpret(&program)
    }

    #[test]
    fn test_var_and_print() {
        let result = run(r#"var x = 42
print(x)"#);
        assert!(result.errors.is_empty(), "Errors: {:?}", result.errors);
        assert_eq!(result.output.trim(), "42");
    }

    #[test]
    fn test_arithmetic() {
        let result = run("var x = 2 + 3 * 4\nprint(x)");
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "14");
    }

    #[test]
    fn test_string_concat() {
        let result = run(r#"var msg = "hello" + " " + "world"
print(msg)"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "hello world");
    }

    #[test]
    fn test_if_true() {
        let result = run(r#"var x = 10
if x < 20 {
    print("yes")
}"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "yes");
    }

    #[test]
    fn test_if_false_else() {
        let result = run(r#"var x = 30
if x < 20 {
    print("small")
} else {
    print("big")
}"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "big");
    }

    #[test]
    fn test_while_loop() {
        let result = run(r#"var i = 0
while i < 5 {
    i = i + 1
}
print(i)"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "5");
    }

    #[test]
    fn test_function() {
        let result = run(r#"fn add(a, b) {
    return a + b
}
var result = add(3, 4)
print(result)"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "7");
    }

    #[test]
    fn test_recursion() {
        let result = run(r#"fn factorial(n) {
    if n <= 1 {
        return 1
    }
    return n * factorial(n - 1)
}
print(factorial(5))"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "120");
    }

    #[test]
    fn test_execution_trace() {
        let result = run("var x = 10\nvar y = 20");
        assert!(result.errors.is_empty());
        assert!(!result.execution_trace.is_empty());
        // Should have at least 2 steps (one per var_decl)
        assert!(result.execution_trace.len() >= 2);
    }

    #[test]
    fn test_division_by_zero() {
        let result = run("var x = 10 / 0");
        assert!(!result.errors.is_empty());
        assert!(result.errors[0].to_string().contains("Divisão por zero"));
    }

    #[test]
    fn test_undefined_variable() {
        let result = run("print(undefined_var)");
        assert!(!result.errors.is_empty());
        assert!(result.errors[0].to_string().contains("não foi declarada"));
    }

    #[test]
    fn test_scope_isolation() {
        let result = run(r#"var x = 1
if true {
    var y = 2
    print(y)
}
print(x)"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output, "2\n1\n");
    }

    #[test]
    fn test_infinite_loop_protection() {
        let mut interp = Interpreter::new().with_max_steps(100);
        let (tokens, _) = tokenize("while true { var x = 1 }");
        let program = parse(tokens, "while true { var x = 1 }").unwrap();
        let result = interp.interpret(&program);
        assert!(!result.errors.is_empty());
        assert!(result.errors[0].to_string().contains("Limite de execução"));
    }

    #[test]
    fn test_break_in_loop() {
        let result = run(r#"var i = 0
while true {
    if i == 3 {
        break
    }
    i = i + 1
}
print(i)"#);
        assert!(result.errors.is_empty());
        assert_eq!(result.output.trim(), "3");
    }

    fn run_with_input(source: &str, input: &[&str]) -> InterpreterResult {
        let (tokens, _) = tokenize(source);
        let program = parse(tokens, source).expect("Parse failed");
        interpret_with_input(&program, input.iter().map(|s| s.to_string()).collect())
    }

    #[test]
    fn test_read_converts_typed_text() {
        let source = "var a = read()\nvar b = read()\nvar c = read()\nvar d = read()\nprint(a + b)";
        let result = run_with_input(source, &["2", "3.5", "-7", "Ana"]);
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert!(!result.awaiting_input);
        assert_eq!(result.memory_state.get("a"), Some(&Value::Int(2)));
        assert_eq!(result.memory_state.get("b"), Some(&Value::Float(3.5)));
        assert_eq!(result.memory_state.get("c"), Some(&Value::Int(-7)));
        assert_eq!(result.memory_state.get("d"), Some(&Value::String("Ana".into())));
        assert_eq!(result.output, "2\n3.5\n-7\nAna\n5.5\n");
    }

    #[test]
    fn test_read_keeps_non_numeric_text() {
        for (typed, expected) in [
            (" 42 ", Value::Int(42)),
            ("3,5", Value::String("3,5".into())),
            ("1e5", Value::String("1e5".into())),
            (".5", Value::String(".5".into())),
            ("inf", Value::String("inf".into())),
            ("true", Value::String("true".into())),
            ("", Value::String(String::new())),
            ("99999999999999999999", Value::String("99999999999999999999".into())),
        ] {
            assert_eq!(Value::from_input(typed), expected, "{typed:?}");
        }
    }

    #[test]
    fn test_read_prompt_is_shown_and_echoed() {
        let result = run_with_input("var nome = read(\"Nome: \")\nprint(\"Oi, \" + nome)", &["Lia"]);
        assert!(result.errors.is_empty());
        assert_eq!(result.output, "Nome: Lia\nOi, Lia\n");
        let step = result.execution_trace.iter().find(|s| s.action == "read").unwrap();
        assert_eq!(step.output.as_deref(), Some("Nome: Lia\n"));
        assert_eq!(step.line, 1);
    }

    #[test]
    fn test_read_without_input_pauses_execution() {
        let source = "print(\"início\")\nvar idade = read(\"Idade: \")\nprint(idade + 1)";
        let result = run_with_input(source, &[]);
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert!(result.awaiting_input);
        assert_eq!(result.output, "início\nIdade: ");

        let result = run_with_input(source, &["17"]);
        assert!(!result.awaiting_input);
        assert_eq!(result.output, "início\nIdade: 17\n18\n");
    }

    #[test]
    fn test_read_inside_function_and_loop() {
        let source = "fn ler() { return read() }\nvar soma = 0\nfor i in 3 { soma += ler() }\nprint(soma)";
        let result = run_with_input(source, &["1", "2"]);
        assert!(result.awaiting_input);
        assert!(result.errors.is_empty());
        let result = run_with_input(source, &["1", "2", "3"]);
        assert_eq!(result.output, "1\n2\n3\n6\n");
    }

    #[test]
    fn test_runtime_error_after_read_is_reported() {
        let result = run_with_input("var d = read()\nprint(10 / d)", &["0"]);
        assert!(!result.awaiting_input);
        assert!(result.errors[0].to_string().contains("Divisão por zero"));
    }

    fn error_of(source: &str) -> String {
        let result = run(source);
        assert!(!result.errors.is_empty(), "esperava erro em {source:?}");
        result.errors[0].to_string()
    }

    #[test]
    fn test_vector_basics() {
        let result = run("var v = [10, 20, 30]\nv[1] = 25\nv[2] += 5\nprint(v)\nprint(v[0] + v[1])\nprint(len(v))");
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(result.output, "[10, 25, 35]\n35\n3\n");
        assert_eq!(
            result.memory_state.get("v"),
            Some(&Value::Array(vec![Value::Int(10), Value::Int(25), Value::Int(35)]))
        );
    }

    #[test]
    fn test_matrix() {
        let source = r#"var m = [[0] * 3] * 2
m[1][2] = 7
m[0][0] += 1
print(m)
print(len(m) + " x " + len(m[0]))
var soma = 0
for linha in m {
    for x in linha {
        soma += x
    }
}
print(soma)"#;
        let result = run(source);
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(result.output, "[[1, 0, 0], [0, 0, 7]]\n2 x 3\n8\n");
    }

    #[test]
    fn test_vectors_are_copied() {
        let source = r#"fn zera(v) { v[0] = 0
return v }
var a = [1, 2]
var b = a
b[0] = 9
var c = zera(a)
var linhas = [[1]] * 2
linhas[0][0] = 5
print(a)
print(b)
print(c)
print(linhas)"#;
        let result = run(source);
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(result.output, "[1, 2]\n[9, 2]\n[0, 2]\n[[5], [1]]\n");
    }

    #[test]
    fn test_vector_operators_and_display() {
        let result = run(r#"print([1] + [2, 3])
print([] * 3)
print(2 * ["a"])
print([1, [2.5, "x"], true, null])
print("v = " + [1, 2])
print([1, 2] == [1, 2.0])
print([1, 2] != [1])
print([[1], [2]] == [[1], [2]])
if [] { print("cheio") } else { print("vazio") }
print(len("ação"))"#);
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(
            result.output,
            "[1, 2, 3]\n[]\n[\"a\", \"a\"]\n[1, [2.5, \"x\"], true, null]\nv = [1, 2]\ntrue\ntrue\ntrue\nvazio\n4\n"
        );
    }

    #[test]
    fn test_for_iterates_over_a_copy() {
        let result = run("var v = [1, 2, 3]\nfor x in v {\n v[0] = 100\n print(x)\n}\nprint(v)");
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(result.output, "1\n2\n3\n[100, 2, 3]\n");
        let steps: Vec<_> = result.execution_trace.iter().filter(|s| s.action == "for_iter").collect();
        assert_eq!(steps[0].description, "Repetição for: x = 1");
        assert!(result.execution_trace.iter().any(|s| s.action == "index_assignment"
            && s.description == "Atribuir 'v[0]' = 100"));
    }

    #[test]
    fn test_vector_runtime_errors() {
        assert!(error_of("var v = [1, 2, 3]\nprint(v[3])").contains("Índice 3 fora dos limites: o vetor tem 3 elemento(s), com índices de 0 a 2"));
        assert!(error_of("var v = [1]\nprint(v[-1])").contains("Índice -1 fora dos limites"));
        assert!(error_of("var v = []\nv[0] = 1").contains("o vetor está vazio"));
        assert!(error_of("var v = [1]\nprint(v[0.0])").contains("deve ser um inteiro, mas é do tipo decimal"));
        assert!(error_of("var n = 5\nprint(n[0])").contains("valor do tipo inteiro"));
        assert!(error_of("var v = [1]\nv[0][0] = 2").contains("valor do tipo inteiro"));
        assert!(error_of("print(len(5))").contains("len espera um vetor ou um texto"));
        assert!(error_of("print([1] * -1)").contains("repetir um vetor -1 vezes"));
        assert!(error_of("print([1] + 2)").contains("aos tipos vetor e inteiro"));
        assert!(error_of("print([1] < [2])").contains("aos tipos vetor e vetor"));
        assert!(error_of("print([1, \"a\"] == [1, 2])").contains("aos tipos texto e inteiro"));
        assert!(error_of("print([0] * 1001)").contains("limite de 1000"));
        assert!(error_of("var m = [[0] * 40] * 40").contains("limite de 1000"));
        assert!(error_of("var v = [0] * 1000\nv = v + [1]").contains("limite de 1000"));
        assert!(error_of("var v = [] \nfor i in 20 { v = [v] }").contains("16 níveis"));
    }

    #[test]
    fn test_index_error_points_to_the_index() {
        let result = run("var v = [1]\nprint(v[5])");
        let span = result.errors[0].span().unwrap();
        assert_eq!((span.line, span.column), (2, 9));
    }

    #[test]
    fn test_declared_len_takes_precedence() {
        let result = run("fn len(v) { return 42 }\nprint(len([1]))");
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(result.output, "42\n");
    }

    #[test]
    fn test_memory_state() {
        let result = run("var x = 10\nvar y = 20\nvar z = x + y");
        assert!(result.errors.is_empty());
        assert_eq!(result.memory_state.get("x"), Some(&Value::Int(10)));
        assert_eq!(result.memory_state.get("y"), Some(&Value::Int(20)));
        assert_eq!(result.memory_state.get("z"), Some(&Value::Int(30)));
    }
}
