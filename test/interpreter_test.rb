require 'minitest/autorun'
require_relative '../r-lox/scanner'
require_relative '../r-lox/parser'
require_relative '../r-lox/interpreter'

def rlox_output(source)

    tokens = Scanner.new(source).scan_tokens
    statements = Parser.new(tokens).parse
    interpreter = Interpreter.new
    output = capture_io { interpreter.interpret(statements) }
    output.chomp
end

def rlox_evaluate(source)

    tokens = Scanner.new(source + ';').scan
    statements = Parser.new(tokens).parse
    Interpreter.new.interpret(statements)
end

class EnvironmentTest < Minitest::Test

  def test_define_and_get

    environment = Environment.new
    environment.define('x', 42.0)
    assert_equal 42.0, environment.get('x')
  end

  def test_assign

    environment = Environment.new
    environment.define('x', 42.0)
    environment.assign('x', 100.0)
    assert_equal 100.0, environment.get('x')
  end

  def test_enclosing_environment

    global_environment = Environment.new
    global_environment.define('x', 42.0)

    local_environment = Environment.new(enclosing: global_environment)
    assert_equal 42.0, local_environment.get('x')
  end

  def test_assign_in_enclosing_environment

    global_environment = Environment.new
    global_environment.define('x', 42.0)

    local_environment = Environment.new(enclosing: global_environment)
    local_environment.assign('x', 100.0)
    assert_equal 100.0, global_environment.get('x')
  end

  def test_undefined_variable

    environment = Environment.new
    assert_raises(RuntimeError) { environment.get('y') }
  end

  def test_assign_undefined_variable

    environment = Environment.new
    assert_raises(RuntimeError) { environment.assign('y', 50.0) }
  end
end
