class Communication::Website::CleanAndRebuildJob < Communication::Website::BaseJob
  queue_as :elephants

  def execute
    website.clean_and_rebuild_safely
  end
end