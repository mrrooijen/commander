require "./spec_helper"

class BlockRanException < Exception
end

describe Commander do
  describe "flag" do
    describe "generic" do
      it "raises an exception if both short- and long formats are missing" do
        message = "Flag 'example' requires at least a " +
                  "short flag or a long flag."
        expect_raises(Commander::Flag::Exception, message) do
          Commander::Command.new do |cmd|
            cmd.flags.add :example, long: "", default: false, description: "example description"
          end
        end
      end

      it "raises an exception if short flag doesn't exist" do
        command = Commander::Command.new
        message = "Flag '-f' does not exist"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["-f"])
        end
      end

      it "raises an exception if long flag doesn't exist" do
        command = Commander::Command.new
        message = "Flag '--example' does not exist"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example"])
        end
      end

      it "does not raise an exception if short flag doesn't exist and ignore_unmapped_flags is set" do
        command = Commander::Command.new do |cmd|
          cmd.ignore_unmapped_flags = true

          cmd.run do |options, arguments|
            arguments.should eq ["-f", "file.txt"]
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["-f", "file.txt"])
        end
      end

      it "does not raise an exception if long flag doesn't exist and ignore_unmapped_flags is set" do
        command = Commander::Command.new do |cmd|
          cmd.ignore_unmapped_flags = true

          cmd.run do |options, arguments|
            arguments.should eq ["--file", "file.txt"]
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--file", "file.txt"])
        end
      end

      it "raises an exception if long flag format is invalid" do
        message = "Long flag '-example-flag' is invalid. " +
                  "Long flags must start with a '--', followed by a " +
                  "one or more alphanumeric characters and dashes " +
                  "(i.e. '--example-flag')."
        expect_raises(Commander::Flag::Exception, message) do
          Commander::Command.new do |cmd|
            cmd.flags.add :example, long: "-example-flag", default: false, description: "example description"
          end
        end
      end

      it "raises an exception if short flag format is invalid" do
        message = "Short flag '-example' is invalid. " +
                  "Short flags must start with a '-', followed by a single " +
                  "alphanumeric character (i.e. '-e')."
        expect_raises(Commander::Flag::Exception, message) do
          Commander::Command.new do |cmd|
            cmd.flags.add :example, short: "-example", long: "", default: false, description: "example description"
          end
        end
      end

      it "raises an exception if default doesn't exist" do
        command = Commander::Command.new
        message = "Flag requires a default value " +
                  "-- use String, Int32, Int64, Float32, Float64, Bool"

        expect_raises(Commander::Flag::Exception, message) do
          command.flags.add :example, long: "--example", description: "example description", default: nil
        end
      end

      it "raises an exception if description doesn't exist" do
        command = Commander::Command.new
        message = "Flag 'example' requires a description."

        expect_raises(Commander::Flag::Exception, message) do
          command.flags.add :example, long: "--example", default: false, description: ""
        end
      end

      it "derives the long flag from the symbol" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :suffix_short, default: "", description: "example description"

          cmd.run do |options, _|
            options.suffix_short.should eq "dir"
            raise BlockRanException.new
          end
        end

        command.flags.find { |flag| flag.name == "suffix_short" }.not_nil!.long.should eq "--suffix-short"

        expect_raises(BlockRanException) do
          command.invoke(["--suffix-short", "dir"])
        end
      end
    end

    describe "bool" do
      it "raises an exception if flag receives an argument" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: false, description: "example description"
        end

        message = "The '--example' flag doesn't take any arguments."
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example=true"])
        end
      end

      [true, false].each do |bool|
        it "defaults the option to #{bool}" do
          command = Commander::Command.new do |cmd|
            cmd.flags.add :example, short: "-e", long: "", default: bool, description: "example description"

            cmd.run do |options, _|
              options.example.should eq bool
              raise BlockRanException.new
            end
          end

          expect_raises(BlockRanException) do
            command.invoke([] of String)
          end
        end

        it "sets the option to #{!bool} with --example" do
          command = Commander::Command.new do |cmd|
            cmd.flags.add :example, default: !bool, description: "example description"

            cmd.run do |options, _|
              options.example.should eq bool
              raise BlockRanException.new
            end
          end

          expect_raises(BlockRanException) do
            command.invoke(["--example"])
          end
        end

        it "sets the option to #{!bool} with -e" do
          command = Commander::Command.new do |cmd|
            cmd.flags.add :example, short: "-e", long: "", default: !bool, description: "example description"

            cmd.run do |options, _|
              options.example.should eq bool
              raise BlockRanException.new
            end
          end

          expect_raises(BlockRanException) do
            command.invoke(["-e"])
          end
        end
      end
    end

    describe "string" do
      it "raises an exception if flag is missing an argument" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", default: "example-value", description: "example description"
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example"])
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example="])
        end

        message = "Missing value for argument: -e"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["-e"])
        end
      end

      it "defaults the option to 'example-value'" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: "example-value", description: "example description"

          cmd.run do |options, _|
            options.example.should eq "example-value"
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke([] of String)
        end
      end

      it "sets the option to 'crystal' with --example=" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: "example-value", description: "example description"

          cmd.run do |options, _|
            options.example.should eq "crystal"
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example=crystal"])
        end
      end

      it "sets the option to 'crystal' with --example" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: "example-value", description: "example description"

          cmd.run do |options, _|
            options.example.should eq "crystal"
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example", "crystal"])
        end
      end

      it "sets the option to 'crystal' with -e" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", long: "", default: "example-value", description: "example description"

          cmd.run do |options, _|
            options.example.should eq "crystal"
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["-e", "crystal"])
        end
      end
    end

    describe "int" do
      it "raises an exception if flag is missing an argument" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", default: 1, description: "example description"
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example"])
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example="])
        end

        message = "Missing value for argument: -e"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["-e"])
        end
      end

      it "raises an exception if uncastable type was provided" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 0, description: "example description"
        end

        message = "Invalid value 'not an int' for flag --example\n" +
                  "Required type: Int32"
        expect_raises(Commander::Flag::Exception, message) do
          command.invoke(["--example", "not an int"])
        end
      end

      it "defaults the option to '0'" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 0, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 0
            options.example.should be_a(Int32)
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke([] of String)
        end
      end

      it "sets the option to '9' with --example=" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 0, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example=9"])
        end
      end

      it "sets the option to '9' with --example" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 0, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example", "9"])
        end
      end

      it "sets the option to '9' with -e" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", long: "", default: 0, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["-e", "9"])
        end
      end
    end

    describe "float" do
      it "raises an exception if flag is missing an argument" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", default: 1.9, description: "example description"
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example"])
        end

        message = "Missing value for argument: --example"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["--example="])
        end

        message = "Missing value for argument: -e"
        expect_raises(Commander::Parser::Exception, message) do
          command.invoke(["-e"])
        end
      end

      it "raises an exception if uncastable type was provided" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 1.1, description: "example description"
        end

        message = "Invalid value 'not a float' for flag --example\n" +
                  "Required type: Float64"
        expect_raises(Commander::Flag::Exception, message) do
          command.invoke(["--example", "not a float"])
        end
      end

      it "defaults the option to '1.1'" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 1.1, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 1.1
            options.example.should be_a(Float64)
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke([] of String)
        end
      end

      it "sets the option to '1.9' with --example=" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 1.1, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 1.9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example=1.9"])
        end
      end

      it "sets the option to '1.9' with --example" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, default: 1.1, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 1.9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["--example", "1.9"])
        end
      end

      it "sets the option to '1.9' with -e" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", long: "", default: 1.1, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 1.9
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["-e", "1.9"])
        end
      end

      it "accepts int and casts to float" do
        command = Commander::Command.new do |cmd|
          cmd.flags.add :example, short: "-e", long: "", default: 1.1, description: "example description"

          cmd.run do |options, _|
            options.example.should eq 19.0
            raise BlockRanException.new
          end
        end

        expect_raises(BlockRanException) do
          command.invoke(["-e", "19"])
        end
      end
    end
  end

  describe "persistent flags" do
    it "should persist to child commands" do
      command = Commander::Command.new do |cmd|
        cmd.flags.add :a, short: "-a", long: "", default: false, description: "example description"
        cmd.flags.add :b, short: "-b", long: "", default: false, description: "example description", persistent: true

        cmd.run do |options, arguments|
          arguments.should be_empty
          options.a.should be_true
          options.b.should be_true
          raise BlockRanException.new
        end

        cmd.commands.add do |cmd|
          cmd.use = "a1"

          cmd.flags.add :c, short: "-c", long: "", default: false, description: "example description"
          cmd.flags.add :d, short: "-d", long: "", default: false, description: "example description", persistent: true

          cmd.run do |options, arguments|
            arguments.should be_empty
            options.b.should be_true
            options.c.should be_true
            options.d.should be_true
            raise BlockRanException.new
          end

          cmd.commands.add do |cmd|
            cmd.use = "a2"

            cmd.run do |options, arguments|
              arguments.should be_empty
              options.b.should be_true
              options.d.should be_true
              raise BlockRanException.new
            end
          end
        end

        cmd.commands.add do |cmd|
          cmd.use = "b1"

          cmd.run do |options, arguments|
            arguments.should be_empty
            options.b.should be_true
            raise BlockRanException.new
          end
        end
      end

      expect_raises(BlockRanException) do
        command.invoke(["-a", "-b"])
      end

      expect_raises(BlockRanException) do
        command.invoke(["a1", "-b", "-c", "-d"])
      end

      expect_raises(BlockRanException) do
        command.invoke(["a1", "a2", "-b", "-d"])
      end

      expect_raises(BlockRanException) do
        command.invoke(["b1", "-b"])
      end
    end
  end

  describe "passthrough params" do
    it "passes through any flags or arguments after -- " do
      command = Commander::Command.new do |cmd|
        cmd.flags.add :example, short: "-e", default: "hello", description: "example description"

        cmd.run do |options, arguments|
          options.example.should eq "world"
          arguments.should eq ["--ignored-option", "some-value"]
          raise BlockRanException.new
        end
      end

      expect_raises(BlockRanException) do
        command.invoke(["--example", "world", "--", "--ignored-option", "some-value"])
      end
    end
  end

  describe "argument" do
    it "should extract arguments" do
      command = Commander::Command.new do |cmd|
        cmd.flags.add :a, short: "-a", long: "", default: false, description: "example description"
        cmd.flags.add :b, short: "-b", long: "", default: "example-one", description: "example description"
        cmd.flags.add :c, long: "--c", default: "example-two", description: "example description"
        cmd.flags.add :d, long: "--d", default: "example-three", description: "example description"

        cmd.run do |_, arguments|
          parsed_args = ["arg1", "arg2", "arg3", "arg4", "arg5"]
          arguments.should eq parsed_args
          raise BlockRanException.new
        end
      end

      expect_raises(BlockRanException) do
        command.invoke([
          "arg1",
          "-a",
          "arg2",
          "-b", "value-one",
          "arg3",
          "--c", "value-two",
          "arg4",
          "--d=value-three",
          "arg5",
        ])
      end
    end
  end
end
