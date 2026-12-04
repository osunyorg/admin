module FacetedSearch
  class Facets::Taxonomy < Facets::List
    attr_reader :l10n, :taxonomy, :language, :university

    def initialize(name, params, facets, options)
      @name = name
      @params = params
      @facets = facets
      @options = options
      @l10n = options[:l10n]
      @taxonomy = @l10n.about
      @language = @l10n.language
      @university = @taxonomy.university
    end

    def title
      l10n.to_s
    end

    # Chargées une seule fois : any? et each dans les partials ne relancent pas de requête
    def values
      @values ||= descendants.ordered(language).load
    end

    # Semi-jointure plutôt qu'une jointure : les lignes ne sont pas multipliées
    # (faceted_search 4 n'ajoute plus de DISTINCT), et plusieurs taxonomies se combinent sans alias.
    # WHERE "university_organizations"."id" IN (
    #   SELECT "university_organization_categories_organizations"."organization_id"
    #   FROM "university_organization_categories_organizations"
    #   WHERE "university_organization_categories_organizations"."category_id" IN (...)
    # )
    def add_scope(scope)
      return scope if params_array.blank?
      join_table = Arel::Table.new(association_join_table_name)
      ids = join_table.project(join_table[join_table_foreign_key])
                      .where(join_table[join_table_association_foreign_key].in(params_array))
      scope.where(scope.klass.arel_table[:id].in(ids))
    end

    protected

    def categories_class
      taxonomy.class
    end

    def habtm_reflection
      @association_reflection ||= @facets.model.klass._reflections[:categories].parent_reflection
    end

    # organization_id
    def join_table_foreign_key
      @join_table_foreign_key ||= habtm_reflection.foreign_key
    end

    # category_id
    def join_table_association_foreign_key
      @join_table_association_foreign_key ||= habtm_reflection.association_foreign_key
    end

    # university_organizations_categories
    def association_join_table_name
      @association_join_table_name ||= habtm_reflection.join_table
    end

    def descendants
      categories_class.where(
        university: university,
        id: taxonomy.descendants.pluck(:id)
      )
    end
  end
end