module Communication::Website::WithQuixot
  extend ActiveSupport::Concern

  included do
    after_save :quixot_setup, if: -> { hosted_with_quixot? && !quixot_setup_done? }
    after_save :quixot_golive, if: -> { hosted_with_quixot? && saved_change_to_in_production? && in_production }
  end

  def quixot_s3_url
    return unless hosted_with_quixot? && quixot_identifier.present?
    "s3://#{quixot_identifier}?endpoint=#{Quixot::S3_ENDPOINT}&awssdk=v2&use_path_style=true&region=#{Quixot::S3_REGION}&disable_https=false"
  end

  # 4 options:
  # 1. no quixot hosting at all -> do nothing
  # 2. no repo, quixot hosting : we need to create both
  # 3. repo exists, quixot hosting : only create quixot hosting
  # 4. both exists, quixot hosting needs to change identifier (Waiting for API possibility)
  def quixot_setup
    Communication::Website::Quixot::SetupJob.perform_later(id)
  end

  def quixot_golive
    Communication::Website::Quixot::GoliveJob.perform_later(id)
  end

  # Appelé par Communication::Website::Quixot::SetupJob
  def quixot_setup_safely
    return unless hosted_with_quixot?
    if repository.blank?
      create_github_repository
      sleep 10
    end
    if quixot_identifier.blank?
      quixot_create_bucket
      quixot_update_github_secrets
      sleep 10
      quixot_generate_certificate
      sleep 10
      save
    end
  end

  def quixot_golive_safely
    return unless hosted_with_quixot? && in_production?
    # https://www.test.com -> www.test.com
    new_identifier = URI(url).host
    should_rename = self.quixot_identifier != new_identifier

    if should_rename && !quixot.rename_bucket(self.quixot_identifier, new_identifier)
      raise "Failed to rename bucket from #{self.quixot_identifier} to #{new_identifier}"
    end
    update(quixot_identifier: new_identifier)
  end

  def quixot_destroy_bucket
    return unless hosted_with_quixot?
    quixot.empty_and_delete_bucket(quixot_identifier)
  end

  protected

  def quixot_setup_done?
    hosted_with_quixot? && repository.present? && quixot_identifier.present?
  end

  def quixot_create_bucket
    bucket_info = quixot.create_bucket(quixot_default_identifier)
    update_columns  quixot_identifier: bucket_info[:identifier],
                    quixot_access_key_id: bucket_info[:access_key_id],
                    quixot_secret_access_key: bucket_info[:secret_access_key],
                    url: "https://#{quixot_default_identifier}"
  end

  def quixot_update_github_secrets
    git_repository.update_secrets({
      "QUIXOT_ACCESS_KEY" => quixot_access_key_id,
      "QUIXOT_SECRET" => quixot_secret_access_key
    })
  end

  # cartographie.agit.quixot.osuny.site
  def quixot_default_identifier
    "#{original_localization.to_s.parameterize}.#{university.identifier}.quixot.osuny.site"
  end

  def quixot_generate_certificate
    Faraday.get url
  rescue
    # The certificate is not there yet, it is supposed to fail
    # This first call will generate it
  end

  def quixot
    @quixot ||= Quixot.new
  end
end
