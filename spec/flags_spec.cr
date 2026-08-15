require "./spec_helper"

describe Commander::Flags do
  it "can add flags" do
    collect = Commander::Flags.new
    collect.add :what, short: "-w", default: "what", description: "what"
    collect.add :even, short: "-e", default: "even", description: "even"

    collect.flags.size.should eq(2)
    collect.flags.map(&.name).should eq ["what", "even"]
  end

  it "derives a long flag from underscores in the name" do
    flags = Commander::Flags.new
    flags.add :suffix_short, short: "-s", default: "", description: "suffix"

    flags.flags.first.long.should eq "--suffix-short"
    flags.flags.first.name.should eq "suffix_short"
  end
end
