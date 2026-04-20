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
    peek == TokenType::EOF
  end

  def match?(token_types)
    token_types.each do |token_type|
      if peek.type == token_type
        advance
        return true
      end
    end
    false
  end

  def advance
    token = peek
    @current += 1 unless at_end?
    token
  end

  def peek
    @tokens[@current]
  end
end
