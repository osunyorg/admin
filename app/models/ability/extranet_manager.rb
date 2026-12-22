class Ability::ExtranetManager < Ability

  def initialize(user)
    super
    manage_blocks
    can :manage, Communication::Extranet, university_id: @user.university_id, id: managed_extranets_ids
    cannot [:create, :destroy], Communication::Extranet

    can :manage, Communication::Extranet::Localization, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Post, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Post::Category, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Document, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Document::Category, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Document::Kind, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Connection, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids
    can :manage, Communication::Extranet::Invitation, university_id: @user.university_id, communication_extranet_id: managed_extranets_ids

    can :manage, University::Organization, university_id: @user.university_id
    can :manage, University::Organization::Category, university_id: @user.university_id
    can :manage, University::Person, university_id: @user.university_id
    can :manage, University::Person::Category, university_id: @user.university_id
    can :manage, University::Person::Experience, university_id: @user.university_id
    can :manage, University::Person::Involvement, university_id: @user.university_id

    can :manage, University::Person::Alumnus
    can :manage, Import, university_id: @user.university_id
    can :read, Education::Program, university_id: @user.university_id
    can :read, Education::School, university_id: @user.university_id
    can :manage, Administration::AcademicYear, university_id: @user.university_id
    can :manage, Administration::Cohort, university_id: @user.university_id

    can :manage, User::Favorite, user_id: @user
    can :manage, Communication::Media, university_id: @user.university_id
    can :manage, Communication::Media::Category, university_id: @user.university_id
    can :manage, Communication::Media::Collection, university_id: @user.university_id
    can :manage, Communication::File, university_id: @user.university_id
    can :manage, Communication::File::Category, university_id: @user.university_id

  end

  protected

  def managed_post_localization_ids
    @managed_post_localization_ids ||= begin
      Communication::Extranet::Post::Localization
        .where(communication_extranet_id: managed_extranets_ids)
        .pluck(:id)
    end
  end

  def manage_blocks
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'Communication::Extranet::Post::Localization', about_id: managed_post_localization_ids
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'University::Organization::Localization', about_id: University::Organization::Localization.where(university_id: @user.university_id).pluck(:id)
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'University::Organization::Category::Localization', about_id: University::Organization::Category::Localization.where(university_id: @user.university_id).pluck(:id)
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'University::Person::Localization', about_id: University::Person::Localization.where(university_id: @user.university_id).pluck(:id)
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'University::Person::Category::Localization', about_id: University::Person::Category::Localization.where(university_id: @user.university_id).pluck(:id)
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'Education::Program::Localization', about_id: Education::Program::Localization.where(university_id: @user.university_id).pluck(:id)
    can :manage, Communication::Block, university_id: @user.university_id, about_type: 'Education::School::Localization', about_id: Education::School::Localization.where(university_id: @user.university_id).pluck(:id)
    can :create, Communication::Block
  end

end
