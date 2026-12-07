# zabbix_grafana_integration

Integra um Zabbix Server e um Grafana já instalados **no mesmo host** como datasource, de forma automática e sem intervenção manual na UI.

Esta role **não instala** Zabbix nem Grafana — ela assume que ambos já estão de pé (ver roles [`zabbix_server`](../zabbix_server) e [`grafana_server`](../grafana_server)), e deve ser aplicada depois das duas.

## O que esta role faz

1. Instala o plugin oficial `alexanderzobnin-zabbix-app` no Grafana.
2. Autentica na API do Zabbix como administrador.
3. Cria um grupo de usuários com permissão **somente leitura**, um usuário de serviço dedicado (`grafana-integration`, por padrão) e gera um token de API para ele.
4. Provisiona o datasource do Zabbix no Grafana via arquivo YAML (infraestrutura como código — sem clique nenhum na interface).

Toda a cadeia de criação de usuário/token na API do Zabbix roda **apenas uma vez**: a role verifica se o arquivo de datasource já existe antes de repetir qualquer chamada, porque o token de API só é exibido no momento da criação e não pode ser recuperado depois.

## Requisitos

- Zabbix Server e Grafana já instalados e em execução no mesmo host (ver roles irmãs)
- Ansible >= 2.14

## Variáveis da role

| Variável                           | Padrão                                      | Descrição                                                                                                     |
| ---------------------------------- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `zabbix_api_url`                   | `"http://localhost/zabbix/api_jsonrpc.php"` | Endpoint da API JSON-RPC do Zabbix                                                                            |
| `zabbix_api_admin_user`            | `"Admin"`                                   | Usuário administrador do Zabbix usado para autenticação inicial                                               |
| `zabbix_api_admin_password`        | `"zabbix"`                                  | Senha do administrador. **Alterar em produção** via Ansible Vault — é a senha padrão de instalação do Zabbix. |
| `zabbix_integration_usergroup`     | `"Grafana Integration"`                     | Nome do grupo de usuários criado para a integração                                                            |
| `zabbix_integration_hostgroup`     | `"Zabbix servers"`                          | Grupo de hosts ao qual a permissão de leitura é concedida                                                     |
| `zabbix_integration_role`          | `"User role"`                               | Role de usuário do Zabbix atribuída ao usuário de integração                                                  |
| `zabbix_integration_username`      | `"grafana-integration"`                     | Nome do usuário de serviço criado no Zabbix                                                                   |
| `zabbix_integration_user_password` | `"ChangeMe123!"`                            | Senha do usuário de serviço. **Alterar em produção** via Ansible Vault.                                       |
| `zabbix_integration_token_name`    | `"grafana-datasource-token"`                | Nome do token de API gerado                                                                                   |
| `grafana_zabbix_plugin_name`       | `"alexanderzobnin-zabbix-app"`              | Plugin do Grafana instalado                                                                                   |
| `grafana_zabbix_datasource_name`   | `"Zabbix"`                                  | Nome do datasource criado no Grafana                                                                          |

## Observações de segurança

- As tasks que trafegam credenciais (login administrativo na API do Zabbix e criação do usuário de integração) usam `no_log: true`, evitando que senhas apareçam em logs do Ansible.
- O usuário de integração recebe permissão **somente leitura**, nunca a conta Admin é usada diretamente no datasource do Grafana.

## Exemplo de uso (stack completa)

```yaml
- hosts: monitoring_servers
  become: true
  vars:
      zabbix_db_password: "{{ vault_zabbix_db_password }}"
      grafana_admin_password: "{{ vault_grafana_admin_password }}"
      zabbix_api_admin_password: "{{ vault_zabbix_api_admin_password }}"
      zabbix_integration_user_password: "{{ vault_zabbix_integration_user_password }}"
  roles:
      - zabbix_server
      - grafana_server
      - zabbix_grafana_integration
```

## Testando com Molecule

Como esta role depende das outras duas, o cenário de teste aplica as três em sequência dentro do mesmo container descartável (simulando um host de produção do zero):

```bash
cd zabbix_grafana_integration
molecule converge
molecule verify
```

## Autor

Ettory Martins — _Site Reliability Engineer_
[github.com/ettory-automation](https://github.com/ettory-automation)

## Licença

Este projeto é licenciado sob a [PolyForm Strict License 1.0.0](./LICENSE).
