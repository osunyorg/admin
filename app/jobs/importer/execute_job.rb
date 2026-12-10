class Importer::ExecuteJob < ApplicationJob
  queue_as :cats

  def perform(import)
    importer_class = "Importers::#{import.kind.camelize}".constantize
    importer_class.execute(import)
  end
end