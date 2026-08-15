module Commander::Macros
  macro expand_command(inherited, &block)
    {% exprs = if block.body.is_a?(Nop)
                 [] of ASTNode
               elsif block.body.is_a?(Expressions)
                 block.body.expressions
               else
                 [block.body]
               end %}

    {% flags = [] of ASTNode %}
    {% for flag in inherited %}
      {% flags << flag %}
    {% end %}

    {% for expr in exprs %}
      {% if expr.is_a?(Call) && expr.name.stringify == "add" && expr.receiver.is_a?(Call) && expr.receiver.name.stringify == "flags" %}
        {% if expr.block %}
          {% expr.raise "cmd.flags.add { |flag| } is no longer supported; use cmd.flags.add :name, default: ..., description: ..." %}
        {% elsif expr.args.empty? || !expr.args.first.is_a?(SymbolLiteral) %}
          {% expr.raise "cmd.flags.add requires a symbol name, e.g. cmd.flags.add :env, default: \"...\", description: \"...\"" %}
        {% else %}
          {% default = nil %}
          {% found_default = false %}
          {% persistent = false %}
          {% unless expr.named_args.is_a?(Nop) %}
            {% for narg in expr.named_args %}
              {% if narg.name.stringify == "default" %}
                {% default = narg.value %}
                {% found_default = true %}
              {% elsif narg.name.stringify == "persistent" && narg.value.is_a?(BoolLiteral) && narg.value %}
                {% persistent = true %}
              {% end %}
            {% end %}
          {% end %}
          {% unless found_default %}
            {% expr.raise "cmd.flags.add :#{expr.args.first.id} requires default:" %}
          {% end %}
          {% flags << {name: expr.args.first, default: default, persistent: persistent} %}
        {% end %}
      {% end %}
    {% end %}

    {% persist = [] of ASTNode %}
    {% for flag in flags %}
      {% if flag[:persistent] %}
        {% persist << flag %}
      {% end %}
    {% end %}

    {% child_i = 0 %}
    {% for expr in exprs %}
      {% if expr.is_a?(Call) && expr.name.stringify == "run" && expr.block %}
        {% opt_arg = expr.block.args.size > 0 ? expr.block.args[0].id : "options".id %}
        {% arg_arg = expr.block.args.size > 1 ? expr.block.args[1].id : "_".id %}
        {{expr.receiver}}.run do |__commander_raw, {{arg_arg}}|
          {% if flags.empty? %}
            {{opt_arg}} = ::Commander::OptionsView.new(NamedTuple.new)
          {% else %}
            {{opt_arg}} = ::Commander::OptionsView.new({
              {% for flag in flags %}
                {{flag[:name].id}}: __commander_raw.value({{flag[:name].id.stringify}}).as(typeof({{flag[:default]}})),
              {% end %}
            })
          {% end %}
          {{expr.block.body}}
        end
      {% elsif expr.is_a?(Call) && expr.name.stringify == "add" && expr.receiver.is_a?(Call) && expr.receiver.name.stringify == "commands" && expr.block %}
        {{expr.receiver}}.add do |{{expr.block.args[0].id}}|
          ::Commander::Macros.expand_command({{persist}}) {{expr.block}}
        end
        {% child_i += 1 %}
      {% else %}
        {{expr}}
      {% end %}
    {% end %}
  end
end

class Commander::Command
  macro new(*args, **kwargs, &block)
    {% if block %}
      {% unless block.args.size > 0 %}
        {% raise "Commander::Command.new requires a block argument, e.g. Command.new do |cmd| ... end" %}
      {% end %}
      %cmd = ::Commander::Command.create({{args.splat}} {{kwargs.double_splat}})
      {{block.args.first.id}} = %cmd
      ::Commander::Macros.expand_command([] of Nil) {{block}}
      %cmd
    {% else %}
      ::Commander::Command.create({{args.splat}} {{kwargs.double_splat}})
    {% end %}
  end
end
