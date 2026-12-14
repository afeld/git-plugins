describe 'git-merge-no-whitespace' do
  it "merges the branch it's given" do
    `git checkout --quiet -b main`
    `git commit --quiet --allow-empty -m "foo"`
    `git checkout --quiet -b feature`
    `git commit --quiet --allow-empty -m "feature work"`
    `git checkout --quiet main`
    execute('git merge-no-whitespace feature 2>&1')
    expect(execute('git log -1 --format=%s')).to eq("feature work\n")
  end
end
