class Communication::Website::CleanAndRebuildJob < Communication::Website::BaseJob
  # This job enqueues IdentifyJob, which is an elephant job.
  # We use the whales queue to allow parallel processing during the daily job.
  queue_as :whales

  def execute
    website.clean_and_rebuild_safely
  end
end
