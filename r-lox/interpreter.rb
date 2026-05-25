require_relative 'token_type'
require_relative 'environment'
require_relative 'function'
require_relative 'resolver'

class Interpreter
  def initialize
    @globals = Environment.new
    @environment = @globals
    @locals = {}.compare_by_identity
  end

  def interpret(statements)
    Resolver.new(self).resolve(statements)
    last_value = nil
    statements.each { |statement| last_value = execute(statement) }
    last_value
  end

  def resolve(expression, depth)
    @locals[expression] = depth
  end

  def execute(statement)
    case statement
    in PrintStatement                 then execute_print(statement)
    in ExpressionStatement            then execute_expression(statement)
    in VariableDeclarationStatement   then execute_variable_declaration(statement)
    in BlockStatement                 then execute_block(statement.statements, Environment.new(enclosing: @environment))
    in FunctionDeclarationStatement   then execute_function_declaration(statement)
    in ReturnStatement                then execute_return(statement)
    in IfStatement                    then execute_if(statement)
    in WhileStatement                 then execute_while(statement)
    else
      raise "Unknown statement type: #{statement.class}"
    end
  end

  def execute_print(statement)
    value = evaluate(statement.expression)
    puts rlox_to_string(value)
    nil
  end

  def execute_expression(statement)
    evaluate(statement.expression)
  end

  def execute_variable_declaration(statement)
    value = statement.initializer ? evaluate(statement.initializer) : nil
    @environment.define(statement.name.lexeme, value)
    nil
  end

  def execute_block(statements, environment)
    previous = @environment
    @environment = environment
    last_value = nil
    statements.each { |statement| last_value = execute(statement) }
    last_value
  ensure
    @environment = previous
  end

  def execute_function_declaration(statement)
    function = LoxFunction.new(statement, @environment)
    @environment.define(statement.name.lexeme, function)
    nil
  end

  def execute_return(statement)
    value = statement.value ? evaluate(statement.value) : nil
    raise ReturnValue, value
  end

  def execute_if(statement)
    if truthy?(evaluate(statement.condition))
      execute(statement.then_branch)
    elsif statement.else_branch
      execute(statement.else_branch)
    end
    nil
  end

  def execute_while(statement)
    execute(statement.body) while truthy?(evaluate(statement.condition))
    nil
  end

  def evaluate(expression)
    case expression
    in LiteralExpression          then evaluate_literal(expression)
    in GroupingExpression         then evaluate(expression.expression)
    in UnaryExpression            then evaluate_unary(expression)
    in BinaryExpression           then evaluate_binary(expression)
    in LogicalExpression          then evaluate_logical(expression)
    in TernaryExpression          then evaluate_ternary(expression)
    in VariableExpression         then lookup_variable(expression.name.lexeme, expression)
    in AssignmentExpression       then evaluate_assignment(expression)
    in CallExpression             then evaluate_call(expression)
    else
      raise "Unknown expression type: #{expression.class}"
    end
  end

  def evaluate_literal(expression)
    expression.value
  end

  def evaluate_unary(expression)
    right = evaluate(expression.right)
    case expression.operator.type
    when TokenType::MINUS
      -right
    when TokenType::BANG
      !truthy?(right)
    else
      raise "Unknown unary operator: #{expression.operator.lexeme}"
    end
  end

  def evaluate_binary(expression)
    left = evaluate(expression.left)
    right = evaluate(expression.right)

    case expression.operator.type
    when TokenType::PLUS
      unless (left.is_a?(Float) && right.is_a?(Float)) ||
             (left.is_a?(String) && right.is_a?(String))
        raise 'Operands must be two numbers or two strings.'
      end

      left + right
    when TokenType::MINUS
      left - right

    when TokenType::STAR
      left * right

    when TokenType::SLASH
      raise 'Division by zero.' if right.zero?

      left / right

    when TokenType::PERCENT
      raise 'Division by zero.' if right.zero?

      left % right

    when TokenType::GREATER
      left > right

    when TokenType::GREATER_EQUAL
      left >= right

    when TokenType::LESS
      left < right

    when TokenType::LESS_EQUAL
      left <= right

    when TokenType::EQUAL_EQUAL
      left == right

    when TokenType::BANG_EQUAL
      left != right

    else
      raise "Unknown binary operator: #{expression.operator.lexeme}"
    end
  end

  def evaluate_logical(expression)
    left = evaluate(expression.left)

    case expression.operator.type
    when TokenType::OR
      return left if truthy?(left)
    when TokenType::AND
      return left unless truthy?(left)
    else
      raise "Unknown logical operator: #{expression.operator.lexeme}"
    end

    evaluate(expression.right)
  end

  def evaluate_ternary(expression)
    truthy?(evaluate(expression.condition)) ? evaluate(expression.then_branch) : evaluate(expression.else_branch)
  end

  def evaluate_assignment(expression)
    value = evaluate(expression.value)
    distance = @locals[expression]
    if distance
      @environment.assign_at(distance, expression.name.lexeme, value)
    else
      @globals.assign(expression.name.lexeme, value)
    end
    value
  end

  def evaluate_call(expression)
    callee = evaluate(expression.callee)

    raise 'Can only call functions.' unless callee.respond_to?(:call) && callee.respond_to?(:arity)

    arguments = expression.arguments.map { |arg| evaluate(arg) }

    raise "Expected #{callee.arity} arguments but got #{arguments.length}." unless arguments.length == callee.arity

    invoke_function(callee, arguments)
  end

  private

  def lookup_variable(name, expression)
    distance = @locals[expression]
    distance ? @environment.get_at(distance, name) : @globals.get(name)
  end

  def invoke_function(callee, arguments)
    callee.call(self, arguments)
  end

  def truthy?(value)
    !!value
  end

  def rlox_to_string(value)
    return 'nil' if value.nil?
    return 'true' if value == true
    return 'false' if value == false
    return value.to_i.to_s if value.is_a?(Float) && value == value.to_i

    value.to_s
  end
end
