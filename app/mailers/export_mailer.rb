class ExportMailer < ApplicationMailer
  helper :application # Gives access to all helpers defined within `application_helper`
  default template_path: 'mailers/export'

  def admin_administration_alumni(user, language, alumni_filters: {})
    load_base_variables(user, language)

    @alumni = @university.people
                .accessible_by(@user.ability)
                .filter_by(alumni_filters, @language)
                .alumni
                .includes(:cohorts)
                .ordered(@language)

    render_and_attach_xlsx(
      template: "admin/administration/alumni/index",
      filename: "alumni-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx"
    )

    I18n.with_locale(@language.iso_code.to_sym) do
      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: t('mailers.export.admin_administration_alumni.subject') if should_send?(@user.email)
    end
  end

  def admin_administration_cohorts(user, language, cohorts_filters: {}, lifecycle_param: nil)
    load_base_variables(user, language)

    @cohorts = @university.administration_cohorts
                .accessible_by(@user.ability)
                .filter_by(cohorts_filters, @language)
                .at_lifecycle(lifecycle_param, @language)
                .ordered(@language)

    render_and_attach_xlsx(
      template: "admin/administration/cohorts/index",
      filename: "cohorts-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx"
    )

    I18n.with_locale(@language.iso_code.to_sym) do
      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: t('mailers.export.admin_administration_cohorts.subject') if should_send?(@user.email)
    end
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

    render_and_attach_xlsx(
      template: "admin/communication/extranets/alumni/index",
      filename: "alumni-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx"
    )

    I18n.with_locale(@language.iso_code.to_sym) do
      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: t('mailers.export.admin_communication_extranet_alumni.subject') if should_send?(@user.email)
    end
  end

  private

  def load_base_variables(user, language)
    @user = user
    @language = language
    @university = @user.university
    merge_with_university_infos(@university, {})
  end

  def render_and_attach_xlsx(template:, filename:)
    xlsx = render_to_string(
      template: template,
      formats: [:xlsx],
      handlers: [:axlsx],
      layout: false
    )
    attachments[filename] = xlsx
  end
end
