# zabbix_server

Instala e configura um servidor Zabbix 8.0 completo (Zabbix Server + MariaDB + Apache + PHP 8.2 frontend) em Ubuntu 22.04, testado e validado via Molecule/Docker.

## Requisitos

- Ubuntu 22.04 (jammy)
- Ansible >= 2.14
- Collections:
    - `community.mysql` (gerenciamento de banco/usuário MySQL)
- Acesso de rede de saída para os repositórios oficiais do Zabbix e MariaDB

> **Atenção**: esta role instala MariaDB 10.11+ e PHP 8.2+ a partir dos repositórios oficiais (MariaDB Foundation e PPA `ondrej/php`), não dos repositórios padrão do Ubuntu 22.04 — as versões disponíveis por padrão no `apt` do Jammy são mais antigas que as exigidas pelo Zabbix 8.0.

## Variáveis da role

| Variável               | Padrão                               | Descrição                                                                                                                                                                  |
| ---------------------- | ------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `zabbix_version`       | `"8.0"`                              | Versão do Zabbix a instalar                                                                                                                                                |
| `mariadb_version`      | `"10.11"`                            | Versão do MariaDB                                                                                                                                                          |
| `zabbix_db_user`       | `"zabbix"`                           | Usuário do banco de dados do Zabbix                                                                                                                                        |
| `zabbix_db_name`       | `"zabbix"`                           | Nome do banco de dados                                                                                                                                                     |
| `zabbix_db_host`       | `"localhost"`                        | Host do banco de dados                                                                                                                                                     |
| `zabbix_db_password`   | _(sem padrão — obrigatório)_         | Senha do usuário do banco. **Não possui valor padrão de propósito** — deve ser definida via Ansible Vault ou `group_vars` no seu inventário. Nunca commitar em texto puro. |
| `zabbix_srv_port`      | `"10051"`                            | Porta do Zabbix Server                                                                                                                                                     |
| `zabbix_srv`           | `"localhost"`                        | Endereço do Zabbix Server (usado no frontend)                                                                                                                              |
| `zabbix_repo_base_url` | URL oficial do repositório Zabbix    | Normalmente não precisa alterar                                                                                                                                            |
| `zabbix_release_deb`   | Nome do pacote `.deb` do repositório | Normalmente não precisa alterar                                                                                                                                            |

## Observações técnicas

- **Workaround ZBX-22244**: o `systemd` do Zabbix Server tem um bug conhecido de leitura prematura do PID file ao usar o módulo `ansible.builtin.systemd`, fazendo a task de start falhar mesmo quando o serviço sobe corretamente. A role contorna isso iniciando o serviço via `command: systemctl start zabbix-server` com `async`/`poll: 0`, seguido de uma espera explícita pela porta do serviço (`wait_for`). Essa exceção está documentada inline com `# noqa: command-instead-of-module`.
- Dados sensíveis (senha do banco) usam `no_log: true` nas tasks correspondentes, para não vazar em logs do Ansible.

## Exemplo de uso

```yaml
- hosts: monitoring_servers
  become: true
  vars:
      zabbix_db_password: "{{ vault_zabbix_db_password }}"
  roles:
      - zabbix_server
```

## Testando com Molecule

```bash
cd zabbix_server
molecule test      # ciclo completo: create, converge, verify, destroy
molecule converge   # só aplica a role, sem destruir o container
molecule verify     # roda as verificações sem reaplicar
```

## Autor

Ettory Martins — _Site Reliability Engineer_
[github.com/ettory-automation](https://github.com/ettory-automation)

## Licença

Este projeto é licenciado sob a [PolyForm Strict License 1.0.0](./LICENSE).
