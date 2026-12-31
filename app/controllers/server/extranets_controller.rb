class Server::ExtranetsController < Server::ApplicationController
  def index
    @extranets = Communication::Extranet
                  .filter_by(params[:filters], current_language)
                  .ordered(current_language)
                  .page(params[:page])
    breadcrumb
  end

  def show
    @extranet = Communication::Extranet.find(params[:id])
    breadcrumb
  end

  protected

  def breadcrumb
    super
    add_breadcrumb Communication::Extranet.model_name.human(count: 2), server_extranets_path
    add_breadcrumb @extranet, server_extranet_path(@extranet) if @extranet
  end

end
