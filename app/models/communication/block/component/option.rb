class Communication::Block::Component::Option < Communication::Block::Component::Base
  def data
    @data || default_data
  end

  def default_data
    options.first
  end

end
