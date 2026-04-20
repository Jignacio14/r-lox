require_relative 'token_type'
require_relative 'environment'

class Interpreter

    def initialize

        @environment = Environment.new
    end

    def interpret(statements)

        last_value = nil
        statements.each { |statement| last_value = execute(statement) }
        last_value
    end

    def execute(statement)

        case statement
        in PrintStatement then execute_print(statement)
        in ExpressionStatement then execute_expression(statement)
        in VariableDeclarationStatement then execute_variable_declaration(statement)
        in BlockStatement then execute_block(statement, Environment.new(enclosing: @environment))
        in IfStatement then execute_if(statement)
        in WhileStatement then execute_while(statement)
        else
            raise "Unknown statement type: #{statement.class}"
        end
    end

    def execute_print(statement)

        value = evaluate(statement.expression)
        puts value
        nil
    end
end
