require "./spec_helper"

describe Commander do
  it "should render a full example help page" do
    cli = Commander::Command.new do |cmd|
      cmd.use = "my_program"
      cmd.long = "my program's (long) description."

      cmd.flags.add :suffix_short, short: "-s DIR", long: "", default: "",
        description: "Suffix specified using a short flag and descriptive argument."

      cmd.flags.add :suffix_long, long: "--suffix DIR", default: "",
        description: "Suffix specified using a long flag and descriptive argument."

      cmd.flags.add :suffix_dir_on_short, short: "-s DIR", long: "--suffix", default: "",
        description: "Suffix specified using a short flag with descriptive argument and long flag."

      cmd.flags.add :suffix_dir_on_long, short: "-s", long: "--suffix DIR", default: "",
        description: "Suffix specified using a long flag with descriptive argument and short flag."

      cmd.flags.add :suffix_dir_on_both, short: "-s DIR", long: "--suffix DIR", default: "",
        description: "Suffix specified using a long flag with descriptive argument and short flag with descriptive argument."

      cmd.flags.add :env, short: "-e", default: "development",
        description: "The environment to run in."

      cmd.flags.add :port, short: "-p", default: 8080,
        description: "The port to bind to."

      cmd.flags.add :timeout, short: "-t", default: 29.5,
        description: "The wait time before dropping the connection."

      cmd.flags.add :verbose, short: "-v", default: false,
        description: "Enable more verbose logging.", persistent: true

      cmd.commands.add do |cmd|
        cmd.use = "kill <pid>"
        cmd.short = "Kills server by pid."
        cmd.long = cmd.short
        cmd.run do |options, arguments|
          arguments
        end
      end
    end

    cli.help.should eq <<-EOS
      my_program - my program's (long) description.

      Usage:
        my_program [command] [flags] [arguments]

      Commands:
        help [command]  Help about any command.
        kill <pid>      Kills server by pid.

      Flags:
        -e, --env         The environment to run in. default: 'development'
        -h, --help        Help for this command.
        -p, --port        The port to bind to. default: 8080
        -s, --suffix DIR  Suffix specified using a long flag with descriptive argument and short flag with descriptive argument.
        -s, --suffix DIR  Suffix specified using a long flag with descriptive argument and short flag.
        -s, --suffix DIR  Suffix specified using a short flag with descriptive argument and long flag.
            --suffix DIR  Suffix specified using a long flag and descriptive argument.
        -s DIR            Suffix specified using a short flag and descriptive argument.
        -t, --timeout     The wait time before dropping the connection. default: 29.5
        -v, --verbose     Enable more verbose logging.
    EOS

    cli.commands.to_a[1].help.should eq <<-EOS
      kill - Kills server by pid.

      Usage:
        kill <pid> [flags] [arguments]

      Commands:
        help [command]  Help about any command.

      Flags:
        -h, --help     Help for this command.
        -v, --verbose  Enable more verbose logging.
    EOS
  end
end
