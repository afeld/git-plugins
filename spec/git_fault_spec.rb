describe 'git-fault' do
  it "explains how to use it when no filename is given" do
    expect(execute("git fault 2>&1")).to include("git fault <filename>")
    expect($?).not_to be_success
  end

  it "handles filenames with spaces" do
    File.write('a file.txt', "one\ntwo\n")
    `git add .`
    `git commit --quiet -m "foo"`
    expect(execute("git fault 'a file.txt'").strip).to eq("2 Sally Tester")
  end
end
