require_relative 'token_type'

class Parser
  def initialize(tokens)
    @tokens = tokens
    @current = 0
  end

  def parse
    statements = []
    until at_end? statements.append(statement)
    end
    statements
  end

  def statement
    nil
  end

  def at_end?
    peak == TokenType::EOF
  end

  def peak
    @tokens[@current]
  end
end
