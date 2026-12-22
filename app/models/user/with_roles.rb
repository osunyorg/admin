module User::WithRoles
  extend ActiveSupport::Concern

  included do
    attr_accessor :modified_by, :just_autopromoted

    enum :role, {
      visitor: 0,
      contributor: 4,
      author: 5,
      teacher: 10,
      program_manager: 12,
      website_manager: 15,
      extranet_manager: 16,
      alumni_manager: 18,
      admin: 20,
      server_admin: 30
    }

    has_and_belongs_to_many :programs_to_manage,
                            class_name: 'Education::Program',
                            join_table: :education_programs_users,
                            association_foreign_key: :education_program_id

    has_and_belongs_to_many :websites_to_manage,
                            class_name: 'Communication::Website',
                            join_table: :communication_websites_users,
                            association_foreign_key: :communication_website_id

    has_and_belongs_to_many :extranets_to_manage,
                            class_name: 'Communication::Extranet',
                            join_table: :communication_extranets_users,
                            association_foreign_key: :communication_extranet_id

    scope :for_role, -> (role, language = nil) { where(role: role) }

    before_validation :set_default_role, on: :create
    before_validation :check_modifier_role
    after_create :set_university_autopromote_option, if: :just_autopromoted

    def self.roles_with_access_to_global_menu
      roles.keys - ['contributor', 'author', 'website_manager', 'extranet_manager']
    end

    def ability
      @ability ||= Ability.for(self)
    end

    def managed_roles
      User.roles.map do |role_name, role_id|
        next if role_id > User.roles[role]
        role_name
      end.compact
    end

    def managed_websites
      if server_admin?
        Communication::Website.all
      elsif admin?
        Communication::Website.where(university_id: university_id)
      elsif website_manager?
        Communication::Website.where(id: websites_to_manage_ids)
      else
        Communication::Website.none
      end
    end

    def can_display_global_menu?
      User.roles_with_access_to_global_menu.include?(role)
    end

    protected

    def check_modifier_role
      errors.add(:role, 'cannot be set to this role') if modified_by && !modified_by.managed_roles.include?(self.role)
    end

    def set_default_role
      return if server_admin?
      if User.all.empty?
        self.role = :server_admin
      elsif university.can_autopromote_admin?
        self.role = :admin
        self.just_autopromoted = true
      end
    end

    def set_university_autopromote_option
      university.update(admin_already_auto_promoted: true)
    end

  end
end
