class Search::BuildIndexJob < ApplicationJob
  queue_as :elephants

  def perform
    University::SearchResult.build_index
  end
end