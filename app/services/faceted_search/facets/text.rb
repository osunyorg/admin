module FacetedSearch
  class Facets::Text < Facets::Default
    include ActiveRecord::Sanitization

    def placeholder
      @options[:placeholder]
    end

    # Remplace la facette Text de la gem : comme elle, une recherche n'est pas comptée
    # dans la limite de valeurs sélectionnées (FacetedSearch::Facets.max_selected_values)
    def selected_values_count
      0
    end

    def add_scope(scope)
      return scope if params.blank?
      language = facets.language
      scope.for_search_term(params, language)
    end
  end
end