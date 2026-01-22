{%- set heroes = ["Ironman", "Captain America", "Thor", "Hulk", "Black Widow", "Hawkeye"] -%}

{% for i in heroes %}
    {% if i != "Black Widow"%}
    {{ i }}
    {% else %}
        Only female Avenger, {{ i }}
    {% endif %}
{% endfor %}