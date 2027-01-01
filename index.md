---
layout: page
---

Started in November 2023, this blog is a supplement to, and will eventually be
a replacement for, an [older blog](http://dankelley.github.io/blog/) that had
become difficult to maintain.

{% assign years = site.posts | group_by_exp: "post", "post.date | date: '%Y'" %}
{% for year in years %}
<details {% if forloop.first %}open{% endif %}>
<summary><strong>{{ year.name }}</strong> ({{ year.size }})</summary>
<ul>
{% for post in year.items %}
<li>{{ post.date | date: "%b %-d" }}: <a href="{{ post.url | relative_url }}">{{ post.title | escape }}</a></li>
{% endfor %}
</ul>
</details>
{% endfor %}

