class Server::OptinUsersController < Server::ApplicationController

  def index
    respond_to do |format|
      format.html {
        @users = User.filter_by(params[:filters], current_language)
                     .select(:email)
                     .distinct
                     .where(optin_newsletter: true)
                     .order(:email)
                     .page(params[:page])
        breadcrumb
      }
      format.xlsx {
        ExportMailer.server_optin_users(
          current_user,
          current_language,
          optin_users_filters: params[:filters]&.to_unsafe_hash
        ).deliver_later
        redirect_back(fallback_location: server_optin_users_path, notice: t('admin.export.processing'))
      }
    end
  end

  protected

  def breadcrumb
    super
    add_breadcrumb t('server_admin.optin_users.title'), server_optin_users_path
  end

end
