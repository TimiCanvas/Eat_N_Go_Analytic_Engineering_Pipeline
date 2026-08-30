{% macro store_test_results() %}
    {% set results = run_results %}
    {% if results %}
        {% for r in results %}
            {% if r.unique_id %}
                {% set model_name = r.unique_id.split('.')[1] %}
                {% set test_name = r.unique_id.split('.')[2] %}
                {% set status = r.status | upper %}
                
                {% if status in ['PASS', 'FAIL', 'ERROR', 'WARN'] %}
                    INSERT INTO DB_EAT_N_GO.MARTS.DQ_RUN_RESULTS (run_timestamp, model_name, test_name, status)
                    VALUES ('{{ run_started_at }}', '{{ model_name }}', '{{ test_name }}', '{{ status }}');
                {% endif %}
            {% endif %}
        {% endfor %}
    {% endif %}
{% endmacro %}