require_relative 'r-lox/scanner'

def main 
  scanner = Scanner.new "Hello, world!"
  tokens = scanner.scan
  tokens.each do |token|
    puts token.type
  end
end 

main