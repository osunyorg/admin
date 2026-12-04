class Admin::Communication::Extranets::AlumniController < Admin::Communication::Extranets::ApplicationController
  def index
    respond_to do |format|
      format.html {
        @alumni = @extranet.alumni
                           .filter_by(params[:filters], current_language)
                           .for_alumni_account(params.dig(:filters, :for_alumni_account), @extranet)
                           .alumni
                           .ordered(current_language)
                           .page(params[:page])
        @cohorts_count = @extranet.cohorts.count
        @years_count = @extranet.years.count
        @organizations_count = @extranet.organizations.count
        breadcrumb
        add_breadcrumb Communication::Extranet.human_attribute_name(:feature_alumni)
      }
      format.xlsx {
        ExportMailer.admin_communication_extranet_alumni(
          current_user,
          current_language,
          alumni_filters: params[:filters]&.to_unsafe_hash,
          extranet: @extranet
        ).deliver_later
        redirect_back(fallback_location: admin_communication_extranet_alumni_path(@extranet), notice: t('admin.export.processing'))
      }
    end
  end

  def send_invitation
    person = @extranet.alumni.find(params[:id])
    unless person.user_id
      ExtranetMailer.invitation_message_automatic(@extranet, person).deliver_later
      person.update_column(:invitation_sent_at, Time.current)
      redirect_to admin_communication_extranet_alumni_path(@extranet),
                  notice: t('admin.communication.extranet.alumni.send_invitation.just_sent', name: person.to_s_in(current_language))
    else
      redirect_to admin_communication_extranet_alumni_path(@extranet),
                  alert: t('admin.communication.extranet.alumni.already_active')
    end
  end
end
