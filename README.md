# Zabbix + Grafana Monitoring Stack (Ansible)

Automação completa, testada e idempotente para provisionar uma stack de monitoramento de infraestrutura: **Zabbix Server** (coleta e alertas) integrado ao **Grafana** (visualização), tudo no mesmo host, do zero, sem intervenção manual.

Projeto desenvolvido como base técnica para consultoria de infraestrutura/sustentação em cloud, com foco em qualidade de produção: testes automatizados via Molecule/Docker, lint em nível `production` (ansible-lint), idempotência validada e boas práticas de segurança (Ansible Vault, `no_log` em dados sensíveis).

## Arquitetura

```mermaid
flowchart TB
    subgraph Host["Host único de monitoramento"]
        direction TB
        MariaDB[(MariaDB 10.11+)]
        Apache[Apache + PHP 8.2]
        ZbxSrv[Zabbix Server 8.0]
        ZbxFrontend[Zabbix Frontend]
        Grafana[Grafana]
        Plugin[Plugin alexanderzobnin-zabbix-app]

        ZbxSrv --> MariaDB
        ZbxFrontend --> MariaDB
        Apache --> ZbxFrontend
        Grafana --> Plugin
        Plugin -- API JSON-RPC --> ZbxFrontend
    end

    Admin([Equipe de infra]) -- dashboards --> Grafana
    Monitored[Hosts monitorados] -- métricas --> ZbxSrv
```

## Ordem de execução das roles

```mermaid
flowchart LR
    A[zabbix_server] --> B[grafana_server] --> C[zabbix_grafana_integration]
```

1. **[`zabbix_server`](./zabbix_server)** — instala Zabbix Server 8.0 + MariaDB + Apache + PHP 8.2 frontend.
2. **[`grafana_server`](./grafana_server)** — instala o Grafana a partir do repositório oficial.
3. **[`zabbix_grafana_integration`](./zabbix_grafana_integration)** — integra os dois: instala o plugin, cria um usuário de API somente leitura no Zabbix, e provisiona o datasource no Grafana automaticamente.

Cada role tem seu próprio README com variáveis, requisitos e instruções de teste detalhadas.

## Requisitos

- Ubuntu 22.04 (jammy) no host de destino
- Ansible >= 2.14
- Collection: `community.mysql`
- Para rodar os testes: Docker + Molecule (`pip install molecule molecule-plugins[docker]`)

## Uso em produção

O ponto de entrada é o `site.yml`, que aplica as três roles em sequência:

```yaml
# site.yml
- name: Provisionar stack de monitoramento Zabbix + Grafana
  hosts: monitoring_servers
  become: true
  vars_files:
      - group_vars/all/vault.yml
  roles:
      - zabbix_server
      - grafana_server
      - zabbix_grafana_integration
```

Copie `inventory.ini.example` para `inventory.ini` e ajuste os hosts de destino. Depois, aplique com:

```bash
ansible-playbook -i inventory.ini site.yml --ask-vault-pass
```

Ou use o script de conveniência `run.sh`, que encapsula esse comando:

```bash
./run.sh inventory.ini --ask-vault-pass
```

### Credenciais (Ansible Vault)

Nenhuma senha real deve ser commitada em texto puro. As variáveis sensíveis (`zabbix_db_password`, `grafana_admin_password`, `zabbix_api_admin_password`, `zabbix_integration_user_password`) devem ser definidas em um arquivo criptografado:

```bash
ansible-vault create group_vars/all/vault.yml
```

> A pasta `group_vars/` não existe neste repositório por padrão — ela é criada localmente por quem for aplicar a stack, e nunca deve ser versionada com segredos reais (veja `.gitignore`).

Veja o README de cada role para a lista completa de variáveis sensíveis.

## Testes automatizados

Cada role é testada isoladamente e em conjunto via [Molecule](https://ansible.readthedocs.io/projects/molecule/), usando containers Docker descartáveis:

```bash
# Testar uma role isolada
cd zabbix_server && molecule test

# Testar a stack completa (as três roles em sequência, do zero)
cd zabbix_grafana_integration && molecule test
```

As collections necessárias para os testes (`community.docker`, `community.mysql`) são instaladas automaticamente pelo Molecule a partir do `requirements.yml` de cada role — não é preciso instalá-las manualmente antes de rodar os testes.

Todas as roles foram validadas quanto a:

- ✅ Execução correta na primeira aplicação (`converge`)
- ✅ Idempotência (segunda execução sem alterações, `changed=0`)
- ✅ `ansible-lint` em nível `production` (zero violações)

## Estrutura do repositório

```txt
.
├── README.md
├── LICENSE
├── .gitignore
├── site.yml
├── inventory.ini.example
├── run.sh
├── zabbix_server/
│   ├── README.md
│   ├── defaults/main.yml
│   ├── handlers/main.yml
│   ├── meta/main.yml
│   ├── tasks/main.yml
│   ├── templates/
│   │   ├── zabbix_server.conf.j2
│   │   └── zabbix.conf.php.j2
│   └── molecule/default/
│       ├── molecule.yml
│       ├── requirements.yml
│       ├── create.yml
│       ├── destroy.yml
│       ├── prepare.yml
│       ├── converge.yml
│       └── verify.yml
├── grafana_server/
│   ├── README.md
│   ├── defaults/main.yml
│   ├── handlers/main.yml
│   ├── meta/main.yml
│   ├── tasks/main.yml
│   ├── templates/grafana.ini.j2
│   └── molecule/default/
│       ├── molecule.yml
│       ├── requirements.yml
│       ├── create.yml
│       ├── destroy.yml
│       ├── prepare.yml
│       ├── converge.yml
│       └── verify.yml
└── zabbix_grafana_integration/
    ├── README.md
    ├── defaults/main.yml
    ├── handlers/main.yml
    ├── meta/main.yml
    ├── tasks/main.yml
    ├── templates/zabbix_datasource.yml.j2
    └── molecule/default/
        ├── molecule.yml
        ├── requirements.yml
        ├── create.yml
        ├── destroy.yml
        ├── prepare.yml
        ├── converge.yml
        └── verify.yml
```

## Autor

Ettory Martins — _Site Reliability Engineer_
[github.com/ettory-automation](https://github.com/ettory-automation)

## Licença

Copyright (c) 2026 Ettory Martins de Souza.

Este projeto é licenciado sob a [PolyForm Strict License 1.0.0](./LICENSE) — uso não-comercial (estudo, avaliação) permitido; distribuição, modificação e uso comercial são reservados ao autor.
