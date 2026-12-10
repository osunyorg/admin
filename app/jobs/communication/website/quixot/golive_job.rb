class Communication::Website::Quixot::GoliveJob < Communication::Website::BaseJob
  queue_as :mice

  def execute
    website.quixot_golive_safely
  end
end
