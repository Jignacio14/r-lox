class Environment

    def initialize(enclosing: nil)

        @values = {}
        @enclosing = enclosing
    end

    def define(name, value)

        @values[name] = value
    end

    def get(name)

        return @values[name] if @values.key?(name)
        return @enclosing.get(name) if @enclosing

        raise "Undefined variable '#{name}'."
    end

    def assign(name, value)

        if @values.key?(name)

            @values[name] = value
            return
        end

        if @enclosing

            @enclosing.assign(name, value)
            return
        end

        raise "Undefined variable '#{name}'."
    end
end
