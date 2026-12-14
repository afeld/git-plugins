describe 'git-dirty' do
  def dirty?
    execute('git dirty')
    !$?.success?
  end

  it "succeeds when the tree is clean" do
    expect(dirty?).to be false
  end

  it "fails when there are changes" do
    FileUtils.touch('file.txt')
    expect(dirty?).to be true
  end

  # exit codes wrap around at 256
  it "fails when there are exactly 256 changes" do
    256.times { |i| FileUtils.touch("file#{i}.txt") }
    expect(dirty?).to be true
  end
end
