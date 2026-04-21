# rubocop:disable Style/OneClassPerFile
class Statement
  def initialize(*); end
end

class ExpressionStatement < Statement
  attr_reader :expression

  def initialize(expression)
    super()
    @expression = expression
  end
end

class PrintStatement < Statement
  attr_reader :expression

  def initialize(expression)
    super()
    @expression = expression
  end
end

class BlockStatement < Statement
  attr_reader :statements

  def initialize(statements)
    super()
    @statements = statements
  end
end

class VariableDeclarationStatement < Statement
  attr_reader :name, :initializer

  def initialize(name, initializer)
    super()
    @name = name
    @initializer = initializer
  end
end

class IfStatement < Statement
  attr_reader :condition, :then_branch, :else_branch

  def initialize(condition, then_branch, else_branch)
    super()
    @condition = condition
    @then_branch = then_branch
    @else_branch = else_branch
  end
end

class WhileStatement < Statement
  attr_reader :condition, :body

  def initialize(condition, body)
    super()
    @condition = condition
    @body = body
  end
end
# rubocop:enable Style/OneClassPerFile
