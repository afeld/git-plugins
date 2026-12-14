describe 'git-fault' do
  it "handles filenames with spaces" do
    File.write('a file.txt', "one\ntwo\n")
    `git add .`
    `git commit --quiet -m "foo"`
    expect(execute("git fault 'a file.txt'").strip).to eq("2 Sally Tester")
  end
end
