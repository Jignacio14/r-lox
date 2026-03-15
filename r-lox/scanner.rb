require_relative 'token'
require_relative 'tokenType'

class Scanner
  def initialize(source)
    @current = 0
    @source = source
    @line = 1
  end

  def scan
    @source.each_char do |char|
      puts char
    end
    [Token.new(TokenType::EOF)]
  end
end
