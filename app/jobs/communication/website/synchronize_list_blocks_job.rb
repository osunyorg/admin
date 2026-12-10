class Communication::Website::SynchronizeListBlocksJob < ApplicationJob
  # This job can load a lot of objects, thus the whales queue
  queue_as :whales

  DELAY = 5.minutes

  # Différé pour regrouper les rafales : tant qu'un job attend,
  # la règle de concurrence d'ApplicationJob refuse les suivants.
  def self.perform_grouped(website, template_kind)
    set(wait: DELAY).perform_later(website, template_kind)
  end

  def perform(website, template_kind)
    abouts(website, template_kind).each do |about|
      website.generate_git_file_for_object(about)
    end
  end

  private

  def abouts(website, template_kind)
    website.blocks
           .where(template_kind: template_kind)
           .map { |block| block.about }
           .uniq
  end

end
