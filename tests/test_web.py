def test_apache_instalado(host):
    assert host.package("apache2").is_installed


def test_configuracao_apache(host):
    configuracao = host.file("/etc/apache2/apache2.conf")

    assert configuracao.exists
    assert configuracao.is_file


def test_apache_ativo(host):
    assert host.service("apache2").is_running


def test_apache_habilitado(host):
    assert host.service("apache2").is_enabled


def test_porta_http(host):
    assert host.socket("tcp://0.0.0.0:80").is_listening


def test_porta_loopback(host):
    assert host.socket("tcp://127.0.0.1:80").is_listening


def test_pagina_inicial(host):
    pagina = host.file("/var/www/html/index.html")

    assert pagina.exists
    assert pagina.is_file
    assert pagina.size > 0


def test_pagina_publica(host):
    pagina = host.file("/var/www/html/index.html")

    assert pagina.user == "www-data"
    assert pagina.group == "www-data"
    assert pagina.mode == 0o644


def test_conteudo_html(host):
    pagina = host.file("/var/www/html/index.html")

    assert pagina.contains("<h1>Servidor web provisionado com Ansible</h1>")
    assert pagina.contains("Projeto DevOps")
