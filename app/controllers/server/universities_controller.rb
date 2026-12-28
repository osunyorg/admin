class Server::UniversitiesController < Server::ApplicationController

  load_and_authorize_resource

  def index
    @universities =  @universities.filter_by(params[:filters], current_language)
                                  .ordered
                                  .page(params[:page])
    breadcrumb
  end

  def potential
    @universities =  @universities.with_websites_in_production
                                  .not_contributing
                                  .ordered
    breadcrumb
    add_breadcrumb t('server_admin.universities.contributions_potential')
  end

  def show
    @websites =  @university.websites
                            .ordered(current_language)
                            .page(params[:page])
    @extranets = @university.extranets
                            .ordered(current_language)
                            .page(params[:extranets_page])
    @admin_users = @university.users
                              .admin
                              .ordered(current_language)
                              .page(params[:users_page])
    breadcrumb
  end

  def new
    breadcrumb
  end

  def edit
    breadcrumb
    add_breadcrumb t('edit')
  end

  def create
    @university.source_university_id = current_university.id
    if @university.save
      redirect_to [:server, @university], notice: t('admin.successfully_created_html', model: @university.to_s)
    else
      breadcrumb
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @university.update(university_params)
      redirect_to [:server, @university], notice: t('admin.successfully_updated_html', model: @university.to_s)
    else
      breadcrumb
      add_breadcrumb t('edit')
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @university.destroy
    redirect_to server_universities_url, notice: t('admin.successfully_destroyed_html', model: @university.to_s)
  end

  protected

  def breadcrumb
    super
    add_breadcrumb University.model_name.human(count: 2), server_universities_path
    if @university
      if @university.persisted?
        add_breadcrumb @university, [:server, @university]
      else
        add_breadcrumb t('create')
      end
    end
  end

  def university_params
    attribute_names = [
      :name, :address, :zipcode, :city, :country,
      :private, :identifier, :logo, :logo_delete,
      :has_sso, :sso_target_url, :sso_cert, :sso_name_identifier_format, :sso_mapping, :sso_button_label,
      :invoice_date, :contribution_amount,
      :is_really_a_university,
      :default_language_id, language_ids: [],
      file_server_attributes: [:id, :url, :ftp_host, :ftp_port, :ftp_username, :ftp_password, :ftp_path]
    ]
    attribute_names << :default_github_access_token unless params[:university][:default_github_access_token].blank?
    if params[:university][:file_server_attributes]&.[](:ftp_password).blank?
      params[:university][:file_server_attributes]&.delete(:ftp_password)
    end
    params.require(:university).permit(attribute_names)
  end

end
