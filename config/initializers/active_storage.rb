# https://stackoverflow.com/questions/8895103/how-can-i-keep-my-initializer-configuration-from-being-lost-in-development-mode
Rails.application.config.to_prepare do
  ActiveStorage::Engine.config.active_storage.content_types_to_serve_as_binary.delete('image/svg+xml')

  # Hook ActiveStorage::Attachment to add brand_id to attachments records
  ActiveStorage::Attachment.class_eval do
    acts_as_paranoid

    after_save :denormalize_university_id_for_blob

    # As we use paranoid on records, we may need to access the record even if it soft deleted
    def record
      return if record_type.nil?
      record_class = record_type.safe_constantize
      # Le record_type ne correspond plus à une classe existante : pièce jointe
      # orpheline. On renvoie nil (pas d'effet de bord destructeur dans un reader).
      # Le nettoyage effectif est fait par Migrations::CleanOrphanAttachments.
      return if record_class.nil?
      record_class.unscoped { super }
    end

    def denormalize_university_id_for_blob
      university_id = case self.record.class.name
      when 'University'
          self.record.id
        when 'ActiveStorage::VariantRecord'
          self.record.blob.university_id
        else
          self.record.university_id
      end

      self.blob.update_column(:university_id, university_id)
    end

    private

    # Override ActiveStorage::Attachment#dependent because the attachement is now soft_destroyed the record might have been previously destroyed
    # Base method: https://github.com/rails/rails/blob/v8.1.1/activestorage/app/models/active_storage/attachment.rb#L154
    def dependent
      return if record.nil?
      record.attachment_reflections[name]&.options&.fetch(:dependent, nil)
    end
  end

  # Override ActiveStorage::Filename#sanitized to remove accents and all special chars
  # Base method: https://github.com/rails/rails/blob/v8.1.4.1/activestorage/app/models/active_storage/filename.rb#L57
  ActiveStorage::Filename.class_eval do
    def sanitized
      sanitized_value = @filename.encode(Encoding::UTF_8, invalid: :replace, undef: :replace, replace: "�")
                          .strip
                          .tr("\u{202E}\u{0000}%$|:;/<>?*\"\t\r\n\\", "-")

      sanitized_extension = File.extname(sanitized_value)
      sanitized_base = File.basename(sanitized_value, sanitized_extension)
      sanitized_base = sanitized_base.parameterize(preserve_case: true)
      [sanitized_base, sanitized_extension].join('')
    end
  end

  module ActiveStorageGitPathStatic
    extend ActiveSupport::Concern

    included do
      has_many  :git_files,
                class_name: "Communication::Website::GitFile",
                as: :about
    end

    def git_path(website)
      "data/media/#{id[0..1]}/#{id}.yml"
    end

    def should_sync_to?(website)
      true
    end

    def can_have_git_file?
      true
    end
  end

  ActiveStorage::Blob.include ActiveStorageGitPathStatic

  module ActiveStorageMediaLibrary
    extend ActiveSupport::Concern

    included do
      has_many  :communication_media_contexts,
                class_name: "Communication::Media::Context",
                foreign_key: :active_storage_blob_id,
                dependent: :destroy
    end
  end

  ActiveStorage::Blob.include ActiveStorageMediaLibrary

  # Les blobs créés en JavaScript, via direcgt_upload, sont créés sans le fichier réel.
  # Le fichier est envoyé ensuite directement sur l'espace de stockage.
  # Il manque donc l'analyse du blob, qui est faite en lazy load.
  module ActiveStorageAnalyzedDimensions
    extend ActiveSupport::Concern

    def width
      analyze_if_needed
      metadata.dig(:width)
    end

    def height
      analyze_if_needed
      metadata.dig(:height)
    end

    def ratio
      ActiveStorage::Utils.ratio(self)
    end

    # format is used when resizing
    def orientation
      ActiveStorage::Utils.format(self)
    end

    private

    def analyze_if_needed
      analyze unless analyzed?
    end
  end

  ActiveStorage::Blob.include ActiveStorageAnalyzedDimensions
end
