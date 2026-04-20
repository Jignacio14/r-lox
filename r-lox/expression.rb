class Expression; end

class BinaryExpression < Expression

    attribute_reader :left, :operator, :right
    def initialize(left, operator, right)
        @left = left
        @operator = operator
        @right = right
    end
end

class GroupingExpression < Expression

    attribute_reader :expression
    def initialize(expression)
        @expression = expression
    end
end

class LiteralExpression < Expression

    attribute_reader :value
    def initialize(value)
        @value = value
    end
end

class UnaryExpression < Expression

    attribute_reader :operator, :right
    def initialize(operator, right)
        @operator = operator
        @right = right
    end
end

class VariableExpression < Expression

    attribute_reader :name
    def initialize(name)
        @name = name
    end
end

class AssignmentExpression < Expression

    attribute_reader :name, :value
    def initialize(name, value)
        @name = name
        @value = value
    end
end

class LogicalExpression < Expression

    attribute_reader :left, :operator, :right
    def initialize(left, operator, right)
        @left = left
        @operator = operator
        @right = right
    end
end 

class TernaryExpression < Expression

    attribute_reader :condition, :then_branch, :else_branch
    def initialize(condition, then_branch, else_branch)
        @condition = condition
        @then_branch = then_branch
        @else_branch = else_branch
    end
end
