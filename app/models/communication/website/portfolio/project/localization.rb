# == Schema Information
#
# Table name: communication_website_portfolio_project_localizations
#
#  id                       :uuid             not null, primary key
#  deleted_at               :datetime
#  featured_image_credit    :text
#  featured_media_alt       :string
#  header_cta               :boolean          default(FALSE)
#  header_cta_label         :string
#  header_cta_url           :string
#  meta_description         :string
#  migration_identifier     :string
#  published                :boolean          default(FALSE)
#  published_at             :datetime
#  slug                     :string
#  subtitle                 :string
#  summary                  :text
#  title                    :string
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  about_id                 :uuid             indexed, uniquely indexed => [language_id]
#  communication_website_id :uuid             indexed
#  featured_media_id        :uuid             indexed
#  language_id              :uuid             uniquely indexed => [about_id], indexed
#  university_id            :uuid             indexed
#
# Indexes
#
#  idx_on_about_id_a668ef6090                  (about_id)
#  idx_on_about_id_language_id_84c7b116b5      (about_id,language_id) UNIQUE
#  idx_on_communication_website_id_e653b6273a  (communication_website_id)
#  idx_on_featured_media_id_4b4222125b         (featured_media_id)
#  idx_on_language_id_25a0c1e472               (language_id)
#  idx_on_university_id_f01fc2c686             (university_id)
#
# Foreign Keys
#
#  fk_rails_3145135b3c  (communication_website_id => communication_websites.id)
#  fk_rails_59ee792a78  (featured_media_id => communication_medias.id) ON DELETE => nullify
#  fk_rails_be29689be2  (language_id => languages.id)
#  fk_rails_c1a10dcae3  (university_id => universities.id)
#  fk_rails_fbc92c5948  (about_id => communication_website_portfolio_projects.id)
#
class Communication::Website::Portfolio::Project::Localization < ApplicationRecord
  acts_as_paranoid

  include Accessible
  # Needs to be included before Sluggable (which is included by Permalinkable)
  include AsDirectObjectLocalization
  include AsLocalization
  include Contentful
  include HasBlobs
  include HasFeaturedMedia
  include HasGitFiles
  include HasUniversity
  include HeaderCallToAction
  include Initials
  include Permalinkable
  include Publishable
  include Sanitizable
  include Shareable
  include WithOpenApi

  belongs_to :website,
              class_name: 'Communication::Website',
              foreign_key: :communication_website_id

  alias :project :about

  has_summernote :summary

  validates :title, presence: true

  scope :ordered, -> (language = nil) { order(year: :desc, title: :asc) }
  scope :latest, -> { published.order(updated_at: :desc).limit(5) }

  def should_sync_to?(website)
    project.allowed_in?(website) &&
    website.active_language_ids.include?(language_id) &&
    published?
  end

  def git_path_relative
    federation_suffix = project.suffix_in(website)
    "projects/#{about.from_day.year}/#{slug}#{federation_suffix}.html"
  end

  def template_static
    "admin/communication/websites/portfolio/projects/static"
  end

  def dependencies
    active_storage_blobs +
    contents_dependencies
  end

  def to_s
    "#{title}"
  end

  protected

  def check_accessibility
    accessibility_merge_array blocks
  end

  def slug_unavailable?(slug)
    self.class.unscoped
              .where(communication_website_id: self.communication_website_id, language_id: language_id, slug: slug)
              .where.not(id: self.id)
              .exists?
  end

  def explicit_blob_ids
    super.concat [
      featured_blob_id,
      shared_image&.blob_id
    ]
  end

end
