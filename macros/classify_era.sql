-- Reusable macro: classify anime into industry eras.
-- Useful across models wherever temporal context matters.

{% macro classify_era(year_column) %}
    case
        when {{ year_column }} < 1990 then 'classic'
        when {{ year_column }} < 2000 then 'golden_age'
        when {{ year_column }} < 2010 then 'digital_transition'
        when {{ year_column }} < 2020 then 'streaming_era'
        else 'modern'
    end
{% endmacro %}
