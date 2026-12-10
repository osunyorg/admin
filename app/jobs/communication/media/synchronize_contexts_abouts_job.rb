class Communication::Media::SynchronizeContextsAboutsJob < ApplicationJob
  # As of Dec 10th 2026, the media with the most contexts has 75 contexts.
  queue_as :cats

  def perform(media)
    abouts(media).each do |about|
      next unless about.respond_to?(:identify_git_files_safely)
      Communication::Website::GitFile::IdentifyJob.perform_later(about)
    end
  end

  private

  def abouts(media)
    media.contexts
          .map { |context| real_about(context) }
          .compact_blank
          .uniq
  end

  def real_about(context)
    context.about.is_a?(Communication::Block) ? context.about.about
                                              : context.about
  end

end
