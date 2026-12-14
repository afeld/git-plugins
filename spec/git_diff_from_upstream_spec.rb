describe 'git-diff-from-upstream' do
  it "shows committed and uncommitted changes since branching off" do
    `git checkout --quiet -b main`
    `git config init.defaultBranch main`
    `git commit --quiet --allow-empty -m "foo"`
    `git checkout --quiet -b feature`
    File.write('committed.txt', "a\n")
    `git add .`
    `git commit --quiet -m "feature work"`
    `git checkout --quiet main`
    File.write('elsewhere.txt', "b\n")
    `git add .`
    `git commit --quiet -m "other work"`
    `git checkout --quiet feature`
    File.write('uncommitted.txt', "c\n")
    `git add uncommitted.txt`
    expect(execute('git diff-from-upstream --name-only').split).to eq(['committed.txt', 'uncommitted.txt'])
  end
end
