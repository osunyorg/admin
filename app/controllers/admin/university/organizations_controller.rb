class Admin::University::OrganizationsController < Admin::University::ApplicationController
  load_and_authorize_resource class: University::Organization,
                              through: :current_university,
                              through_association: :organizations,
                              except: :restore

  include Admin::HasPreview
  include Admin::HasStaticAction
  include Admin::Localizable

  def index
    respond_to do |format|
      format.html {
        @filtered = @organizations.filter_by(params[:filters], current_language)
        @organizations = @filtered.at_lifecycle(params[:lifecycle], current_language)
                                  .ordered(current_language)
                                  .page(params[:page])
        @feature_nav = 'navigation/admin/university/organizations'
        breadcrumb
      }
      format.xlsx {
        ExportMailer.admin_university_organizations(
          current_user,
          current_language,
          organizations_filters: params[:filters]&.to_unsafe_hash,
          lifecycle_param: params[:lifecycle]
        ).deliver_later
        redirect_back(fallback_location: admin_university_organizations_path, notice: t('admin.export.processing'))
      }
    end
  end

  def search
    @term = params[:term].to_s
    @organizations = current_university.organizations
                                       .search_by_siren_or_name(@term, current_language)
                                       .ordered(current_language)
  end

  def picker
    @picker = Osuny::Picker::University::Organization.new(
      university: current_university,
      language: current_language,
      params: params
    )
  end

  def show
    breadcrumb
  end

  def preview
    render layout: 'admin/layouts/preview'
  end

  def new
    @categories = categories
    breadcrumb
  end

  def edit
    @categories = categories
    breadcrumb
    add_breadcrumb t('edit')
  end

  def create
    @organization.created_by = current_user
    if @organization.save
      redirect_to admin_university_organization_path(@organization),
                  notice: t('admin.successfully_created_html', model: @organization.to_s_in(current_language))
    else
      @categories = categories
      breadcrumb
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @organization.update(organization_params)
      redirect_to admin_university_organization_path(@organization),
                  notice: t('admin.successfully_updated_html', model: @organization.to_s_in(current_language))
    else
      load_invalid_localization
      @categories = categories
      breadcrumb
      add_breadcrumb t('edit')
    end
  end

  def destroy
    @organization.destroy
    redirect_to admin_university_organizations_url,
                notice: t('admin.successfully_destroyed_html', model: @organization.to_s_in(current_language))
  end

  def restore
    @organization = current_university.organizations.only_deleted.find(params[:id])
    authorize!(:restore, @organization)
    @organization.restore(recursive: true)
    redirect_to admin_university_organization_path(@organization),
                notice: t('admin.successfully_restored_html', model: @organization.to_s_in(current_language))
  end

  protected

  def prepare_preview
    super
    @body_class += ' full-width'
  end

  def breadcrumb
    super
    add_breadcrumb  University::Organization.model_name.human(count: 2),
                    admin_university_organizations_path
    breadcrumb_for @organization
  end

  def organization_params
    params.require(:university_organization)
          .permit(
            :siren, :kind, :bodyclass,
            :latitude, :longitude,
            :address, :zipcode, :city, :country, :phone, :email, category_ids: [],
            localizations_attributes: [
              :id, :name, :long_name, :slug, :meta_description, :summary, :text,
              :published,
              :address_name, :address_additional,
              :url, :linkedin, :twitter, :mastodon,
              :logo, :logo_delete, :logo_infos,
              :logo_on_dark_background, :logo_on_dark_background_delete, :logo_on_dark_background_infos,
              :shared_image, :shared_image_delete,
              :language_id
            ]
          )
  end

  def categories
    current_university.organization_categories
                      .ordered
  end
end
