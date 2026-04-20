class Statement; end

class ExpressionStatement < Statement

    attribute_reader :expression
    def initialize(expression)
        @expression = expression
    end
end

class PrintStatement < Statement

    attribute_reader :expression
    def initialize(expression)
        @expression = expression
    end
end

class BlockStatement < Statement

    attribute_reader :statements
    def initialize(statements)
        @statements = statements
    end
end

class VariableDeclarationStatement < Statement

    attribute_reader :name, :initializer
    def initialize(name, initializer)
        @name = name
        @initializer = initializer
    end
end

class IfStatement < Statement

    attribute_reader :condition, :then_branch, :else_branch
    def initialize(condition, then_branch, else_branch)
        @condition = condition
        @then_branch = then_branch
        @else_branch = else_branch
    end
end

class WhileStatement < Statement

    attribute_reader :condition, :body
    def initialize(condition, body)
        @condition = condition
        @body = body
    end
end
