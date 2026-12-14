describe 'git-upstream-remote' do
  it "prefers upstream to origin" do
    `git remote add origin ../origin.git`
    `git remote add upstream ../upstream.git`
    expect(execute('git upstream-remote')).to eq("upstream\n")
  end

  it "ignores remotes that only contain the word" do
    `git remote add origin ../origin.git`
    `git remote add old-upstream ../old.git`
    expect(execute('git upstream-remote')).to eq("origin\n")
  end
end
