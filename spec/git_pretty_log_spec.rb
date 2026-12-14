describe 'git-pretty-log' do
  before do
    `git commit --quiet --allow-empty -m "foo"`
  end

  it "leaves color codes out of piped output" do
    expect(execute('git pretty-log')).not_to include("\e[")
  end

  it "includes them when asked to" do
    expect(execute('git pretty-log --color')).to include("\e[")
  end
end
