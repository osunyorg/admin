class ExportMailer < ApplicationMailer
  helper :application # Gives access to all helpers defined within `application_helper`
  default template_path: 'mailers/export', template_name: 'mail'

  def admin_administration_alumni(user, language, alumni_filters: {})
    load_base_variables(user, language)

    @alumni = @university.people
                .accessible_by(@user.ability)
                .filter_by(alumni_filters, @language)
                .alumni
                .includes(:cohorts)
                .ordered(@language)

    mail_with_xlsx(
      xlsx_template: "admin/administration/alumni/index",
      filename: "alumni-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_administration_alumni"
    )
  end

  def admin_administration_cohorts(user, language, cohorts_filters: {}, lifecycle_param: nil)
    load_base_variables(user, language)

    @cohorts = @university.administration_cohorts
                          .accessible_by(@user.ability)
                          .filter_by(cohorts_filters, @language)
                          .at_lifecycle(lifecycle_param, @language)
                          .ordered(@language)

    mail_with_xlsx(
      xlsx_template: "admin/administration/cohorts/index",
      filename: "cohorts-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_administration_cohorts"
    )
  end

  def admin_communication_extranet_alumni(user, language, alumni_filters: {}, extranet: nil)
    load_base_variables(user, language)
    @extranet = extranet

    @alumni = @extranet.alumni
                       .filter_by(alumni_filters, @language)
                       .for_alumni_account(alumni_filters&.dig(:for_alumni_account), @extranet)
                       .alumni
                       .includes(:cohorts)
                       .ordered(@language)

    mail_with_xlsx(
      xlsx_template: "admin/communication/extranets/alumni/index",
      filename: "alumni-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_communication_extranet_alumni"
    )
  end

  def admin_education_program_cohorts(user, language, cohorts_filters: {}, lifecycle_param: nil, program: nil)
    load_base_variables(user, language)
    @program = program

    @cohorts = @program.administration_cohorts
                       .accessible_by(@user.ability)
                       .filter_by(cohorts_filters, @language)
                       .at_lifecycle(lifecycle_param, @language)
                       .ordered(@language)

    # XLSX template, subject and body are the same as admin_administration_cohorts
    mail_with_xlsx(
      xlsx_template: "admin/administration/cohorts/index",
      filename: "cohorts-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_administration_cohorts"
    )
  end

  def admin_education_school_cohorts(user, language, cohorts_filters: {}, lifecycle_param: nil, school: nil)
    load_base_variables(user, language)
    @school = school

    @cohorts = @school.administration_cohorts
                      .accessible_by(@user.ability)
                      .filter_by(cohorts_filters, @language)
                      .at_lifecycle(lifecycle_param, @language)
                      .ordered(@language)

    # XLSX template, subject and body are the same as admin_administration_cohorts
    mail_with_xlsx(
      xlsx_template: "admin/administration/cohorts/index",
      filename: "cohorts-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_administration_cohorts"
    )
  end

  def admin_university_organizations(user, language, organizations_filters: {}, lifecycle_param: nil)
    load_base_variables(user, language)

    @organizations = @university.organizations
                                .accessible_by(@user.ability)
                                .filter_by(organizations_filters, @language)
                                .at_lifecycle(lifecycle_param, @language)
                                .ordered(@language)

    mail_with_xlsx(
      xlsx_template: "admin/university/organizations/index",
      filename: "organizations-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_university_organizations"
    )
  end

  def admin_university_people(user, language, people_filters: {}, lifecycle_param: nil)
    load_base_variables(user, language)

    @people = @university.people
                         .accessible_by(@user.ability)
                         .filter_by(people_filters, @language)
                         .at_lifecycle(lifecycle_param, @language)
                         .ordered(@language)

    mail_with_xlsx(
      xlsx_template: "admin/university/people/index",
      filename: "people-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "admin_university_people"
    )
  end

  def server_optin_users(user, language, optin_users_filters: {})
    load_base_variables(user, language)

    @users = User.filter_by(optin_users_filters, @language)
                 .select(:email)
                 .distinct
                 .where(optin_newsletter: true)
                 .order(:email)

    mail_with_xlsx(
      xlsx_template: "server/optin_users/index",
      filename: "optin-users-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx",
      method_name: "server_optin_users"
    )
  end

  private

  def mail_with_xlsx(xlsx_template:, filename:, method_name:)
    xlsx = render_to_string(
      template: xlsx_template,
      formats: [:xlsx],
      handlers: [:axlsx],
      layout: false
    )
    attachments[filename] = xlsx

    I18n.with_locale(@language.iso_code.to_sym) do
      subject = t("mailers.export.#{method_name}.subject")
      @body = t("mailers.export.#{method_name}.body")

      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: subject if should_send?(@user.email)
    end
  end

  def load_base_variables(user, language)
    @user = user
    @language = language
    @university = @user.university
    merge_with_university_infos(@university, {})
  end
end
