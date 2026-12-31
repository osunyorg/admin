require "test_helper"
require "vips"

# rails test test/services/screenshot_test.rb
class ScreenshotTest < ActiveSupport::TestCase
  setup do
    # Capture Microlink simulée : 3072px de large (Macbook Pro 16)
    png = Vips::Image.black(3072, 5000).write_to_buffer('.png')
    remote = Object.new
    remote.define_singleton_method(:open) { StringIO.new(png) }
    Screenshot.stubs(:capture_url).returns('https://microlink.example.com/capture.png')
    URI.stubs(:parse).with('https://microlink.example.com/capture.png').returns(remote)
  end

  test "capture is resized to the given width, keeping the ratio" do
    image = Vips::Image.new_from_buffer(Screenshot.capture('https://www.example.com', full_page: true, width: 1600).read, '')
    assert_equal 1600, image.width
    assert_equal 2604, image.height
  end

  test "capture is never enlarged" do
    image = Vips::Image.new_from_buffer(Screenshot.capture('https://www.example.com', full_page: false, width: 4000).read, '')
    assert_equal 3072, image.width
  end

  test "capture without width keeps the original size" do
    image = Vips::Image.new_from_buffer(Screenshot.capture('https://www.example.com', full_page: false).read, '')
    assert_equal 3072, image.width
    assert_equal 5000, image.height
  end
end
