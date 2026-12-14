describe 'without remotes' do
  before do
    `git checkout --quiet -b main`
    `git config init.defaultBranch main`
    `git commit --quiet --allow-empty -m "foo"`
  end

  it "uses the local primary branch as the upstream one" do
    expect(execute('git upstream-branch')).to eq("main\n")
  end

  it "has nothing to fetch" do
    expect(execute('git fetch-upstream 2>&1')).to eq("")
    expect($?).to be_success
  end
end
