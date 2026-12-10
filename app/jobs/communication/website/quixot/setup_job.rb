class Communication::Website::Quixot::SetupJob < Communication::Website::BaseJob
  queue_as :mice

  def execute
    website.quixot_setup_safely
  end
end
