# == Schema Information
#
# Table name: communication_websites
#
#  id                           :uuid             not null, primary key
#  about_type                   :string           indexed => [about_id]
#  access_token                 :string
#  apache_config_custom_content :text
#  archive_content              :boolean          default(FALSE)
#  autoupdate_theme             :boolean          default(TRUE)
#  default_time_zone            :string
#  deployment_status_badge      :text
#  deuxfleurs_identifier        :string
#  deuxfleurs_secret_access_key :string
#  feature_agenda               :boolean          default(FALSE)
#  feature_alerts               :boolean          default(FALSE)
#  feature_alumni               :boolean          default(FALSE)
#  feature_hourly_publication   :boolean          default(FALSE)
#  feature_jobboard             :boolean          default(FALSE)
#  feature_portfolio            :boolean          default(FALSE)
#  feature_posts                :boolean          default(TRUE)
#  feature_unpublication_date   :boolean          default(FALSE)
#  git_branch                   :string
#  git_endpoint                 :string
#  git_files_analysed_at        :datetime
#  git_provider                 :integer          default("github")
#  highlighted_in_showcase      :boolean          default(FALSE)
#  hosting                      :integer          default("quixot"), not null
#  in_production                :boolean          default(FALSE)
#  in_production_at             :datetime
#  in_showcase                  :boolean          default(TRUE)
#  kelmscott_active             :boolean          default(FALSE)
#  kelmscott_sync_method        :integer
#  last_sync_at                 :datetime
#  locked_at                    :datetime
#  optin_quixot_migration       :boolean
#  plausible_url                :string
#  quixot_identifier            :string
#  quixot_secret_access_key     :string
#  repository                   :string
#  style                        :text
#  style_updated_at             :date
#  theme_version                :string           default("NA")
#  url                          :string
#  years_before_archive_content :integer          default(3)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  about_id                     :uuid             indexed => [about_type]
#  default_language_id          :uuid             not null, indexed
#  deuxfleurs_access_key_id     :string
#  locked_by_job_id             :uuid
#  quixot_access_key_id         :string
#  synchronization_locked_by_id :uuid             indexed
#  university_id                :uuid             not null, indexed
#
# Indexes
#
#  index_communication_websites_on_about                         (about_type,about_id)
#  index_communication_websites_on_default_language_id           (default_language_id)
#  index_communication_websites_on_synchronization_locked_by_id  (synchronization_locked_by_id)
#  index_communication_websites_on_university_id                 (university_id)
#
# Foreign Keys
#
#  fk_rails_2b6d929310  (default_language_id => languages.id)
#  fk_rails_49c2afa13d  (synchronization_locked_by_id => users.id) ON DELETE => nullify
#  fk_rails_bb6a496c08  (university_id => universities.id)
#
class Communication::Website < ApplicationRecord
  self.filter_attributes += [:access_token, :deuxfleurs_secret_access_key, :quixot_secret_access_key]

  include Favoritable
  include Filterable
  include GeneratesGitFiles
  include HasAbouts
  include HasDependencies
  include HasUniversity
  include Localizable
  include LocalizableOrderByNameScope
  include Searchable
  include WithConfigs
  include WithConnectedObjects
  include WithContentArchive
  include WithDeuxfleurs
  include WithDomCount
  include WithFeatureAgenda
  include WithFeatureAlerts
  include WithFeatureAlumni
  include WithFeatureJobboard
  include WithFeaturePosts
  include WithFeaturePortfolio
  include WithFederations
  include WithGitRepository
  include WithGitRepositoryLock
  include WithHosting
  include WithKelmscott
  include WithLock
  include WithManagers
  include WithOpenApi
  include WithPages
  include WithQuixot
  include WithQuixotMigration
  include WithMenus # Menus must be created after special pages, so we can fill legal menu
  include WithPlausible
  include WithProduction
  include WithProgramCategories
  include WithRealmAdministration
  include WithRealmCommunication
  include WithRealmEducation
  include WithRealmResearch
  include WithRealmUniversity
  include WithScreenshot
  include WithSecurity
  include WithShowcase
  include WithStatusBadge
  include WithStyle
  include WithTheme
  include WithTimeZone

  enum :git_provider, {
    github: 0,
    gitlab: 1
  }

  belongs_to :default_language, class_name: "Language"

  has_many :languages, through: :localizations
  has_many  :active_languages,
            -> { where(communication_website_localizations: { published: true }) },
            through: :localizations,
            source: :language

  before_validation :sanitize_fields
  before_validation :set_default_language,
                    :set_first_localization_as_published,
                    on: :create

  scope :for_search_term, -> (term, language) {
    joins(:university)
      .joins(:localizations)
      .where(communication_website_localizations: { language_id: language.id })
      .where("
        unaccent(universities.name) ILIKE unaccent(:term) OR
        unaccent(communication_website_localizations.name) ILIKE unaccent(:term) OR
        unaccent(communication_websites.url) ILIKE unaccent(:term)
      ", term: "%#{sanitize_sql_like(term)}%")
  }
  scope :for_update, -> (autoupdate, language = nil) { where(autoupdate_theme: autoupdate) }
  scope :with_url, -> { where.not(url: [nil, '']) }
  scope :with_access_token, -> { where.not(access_token: [nil, '']) }

  def self.organized_for(user, language, limit: 6)
    university = user.university
    ability = ::Ability.for(user)
    # Favorites first
    favorites_ids = user.favorites.websites.pluck(:about_id)
    websites =  university.websites
                          .where(id: favorites_ids)
                          .accessible_by(ability)
                          .ordered(language)
                          .collect(&:website)
    # Then the rest
    if websites.count < limit
      remaining = limit - websites.count
      websites += university.websites
                            .where.not(id: favorites_ids)
                            .accessible_by(ability)
                            .ordered(language)
                            .limit(remaining)
                            .collect(&:website)
    end
    websites
  end

  def to_s
    original_localization.to_s
  end

  def dependencies
    # Le website est le SEUL cas d'auto-dépendance
    [self] +
    localizations.in_languages(active_language_ids) +
    configs +
    pages +
    page_categories +
    feature_agenda_dependencies +
    feature_alumni_dependencies +
    feature_jobboard_dependencies +
    feature_portfolio_dependencies +
    feature_posts_dependencies +
    feature_alerts_dependencies +
    menus.in_languages(active_language_ids) +
    indirect_objects_connected_to_website
  end

  def indirect_objects_connected_to_website
    [about].compact +
    alumni +
    cohorts +
    academic_years +
    federated_objects
  end

  # Objets indirects connectés, avec toutes leurs dépendances récursives
  # Méthode utilisée pour vérifier les connexions obsolètes
  def indirect_objects_connected_to_website_recursive
    objects = indirect_objects_connected_to_website
    (
      objects +
      objects.collect(&:recursive_dependencies).flatten
    ).uniq
  end

  def website
    self
  end

  def websites
    [self]
  end

  def website_id
    id
  end

  def move_to_university(new_university_id)
    return if self.university_id == new_university_id
    Communication::Website::MoveToUniversityJob.perform_later(id, { new_university_id: new_university_id })
  end

  def move_to_university_safely(new_university_id)
    return if self.university_id == new_university_id
    update_column :university_id, new_university_id
    recursive_dependencies_following_direct.each do |dependency|
      reconnect_dependency dependency, new_university_id
    end
    git_files.update_all(university_id: new_university_id)
    permalinks.update_all(university_id: new_university_id)
    menu_items.update_all(university_id: new_university_id)
  end

  def domain
    URI.parse(url).host
  rescue URI::InvalidURIError
    ""
  end

  def domain_slug
    domain&.parameterize
  end

  def favorite_attachment
    screenshot
  end

  protected

  def sanitize_fields
    self.git_branch = Osuny::Sanitizer.sanitize(self.git_branch, 'string')
    self.git_endpoint = Osuny::Sanitizer.sanitize(self.git_endpoint, 'string')
    self.plausible_url = Osuny::Sanitizer.sanitize(self.plausible_url, 'string')
    self.repository = Osuny::Sanitizer.sanitize(self.repository, 'string')
    self.url = Osuny::Sanitizer.sanitize(self.url, 'string')
  end

  def set_default_language
    self.default_language_id = self.localizations.first.language_id
  end

  def reconnect_dependency(dependency, new_university_id)
    # puts
    # puts "reconnect dependency #{dependency} - #{dependency.class}"
    unless dependency.respond_to?(:university_id)
      # puts "no university"
      return
    end
    # puts "  respond to university_id"
    # vérifier par les connexions qu'un objet indirect n'est pas utilisé dans un autre website
    if dependency.respond_to?(:connections) && dependency.connections.where.not(website: self).any?
      # puts "other connection found, not moving"
      return
    end
    # puts "  no other connection"
    # il faut si l'objet est une person déconnecter le user éventuellement associé.
    if dependency.is_a? University::Person
      # puts "person, disconnecting from user"
      dependency.update_column :user_id, nil
    end
    # puts "connecting to #{new_university_id}"
    dependency.update_column :university_id, new_university_id
  end
end
