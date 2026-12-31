require "test_helper"
require "vips"

# rails test test/models/communication/website/with_screenshot_test.rb
class Communication::Website::WithScreenshotTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    website_with_github.update_column :url, 'https://www.example.com'
    png = Vips::Image.black(1200, 800).write_to_buffer('.png')
    Screenshot.stubs(:capture).returns(*Array.new(4) { StringIO.new(png) })
  end

  test "touching a website regenerates its git files" do
    # Garde-fou : si ce comportement change, le test suivant ne prouve plus rien.
    assert_enqueued_with job: Communication::Website::GitFile::IdentifyJob, args: [website_with_github] do
      website_with_github.touch
    end
  end

  test "screenshot does not trigger a full regeneration of the website" do
    updated_at_before = website_with_github.updated_at
    jobs = [Communication::Website::GitFile::IdentifyJob, ActiveStorage::AnalyzeJob]
    # Première capture
    assert_no_enqueued_jobs only: jobs do
      website_with_github.screenshot_safely
    end
    assert website_with_github.reload.screenshot.attached?
    assert website_with_github.screenshot_full_page.attached?
    assert website_with_github.screenshot.blob.analyzed?
    # Le cache du showcase est invalidé
    assert website_with_github.updated_at > updated_at_before
    # Remplacement des captures existantes
    assert_no_enqueued_jobs only: jobs do
      website_with_github.screenshot_safely
    end
  end
end
