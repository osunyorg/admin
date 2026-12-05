class Screenshot
  PUBLIC_API = 'https://api.microlink.io'.freeze
  PRO_API = 'https://pro.microlink.io'.freeze
  # Pas de contrainte de hauteur, pour la pleine page
  UNCONSTRAINED_HEIGHT = 10_000_000

  # Renvoie l'image PNG (IO), réduite à `width` si elle est plus large, ou nil en cas d'échec.
  def self.capture(url, full_page:, width: nil)
    screenshot_url = capture_url(url, full_page)
    return if screenshot_url.blank?
    width.present?  ? download_and_resize(screenshot_url, width)
                    : download(screenshot_url)
  rescue StandardError
    # Téléchargement ou traitement impossible
  end

  def self.download(screenshot_url)
    URI.parse(screenshot_url).open
  end

  def self.download_and_resize(screenshot_url, width)
    image = download(screenshot_url).read
    # size: :down ne fait que réduire, jamais agrandir
    resized = Vips::Image.thumbnail_buffer(image, width, height: UNCONSTRAINED_HEIGHT, size: :down)
    StringIO.new(resized.write_to_buffer('.png'))
  end

  # https://microlink.io/docs/api/getting-started/overview
  # https://api.microlink.io/?url=https://www.noesya.coop&screenshot=true&meta=false&device=Macbook%20Pro%2015
  # {
  #   "status": "success",
  #   "data": {
  #     "url": "https://www.noesya.coop/",
  #     "screenshot": {
  #       "size_pretty": "1.25 MB",
  #       "size": 1253017,
  #       "type": "png",
  #       "url": "https://iad.microlink.io/9Yn0uu1Ajg4QX8uKdMqglHSQn0o5nfl9dQiyWfLGUcseMgcnpqjjj_YT0yDDSSnr4YF44cALFaYnEfDafjG09w.png",
  #       "width": 2880,
  #       "height": 1800
  #     }
  #   }
  # }
  def self.capture_url(url, full_page)
    response = HTTParty.get(PRO_API, {
      query: {
        'url': url,
        'screenshot.fullPage': full_page,
        'meta': false,
        'waitForTimeout': 1500,
        'headers': { 'accept-language': 'fr;q=0.9, en;q=0.8' },
        'device': 'Macbook Pro 16'
      },
      headers: {
        'x-api-key' => ENV['MICROLINK_API_KEY']
      }
    })
    begin
      data = JSON.parse(response.body)
      data.dig('data', 'screenshot', 'url')
    rescue
      # In case of service unavailable, we get here because it's not json
    end
  end

  private_class_method :download, :download_and_resize, :capture_url
end
