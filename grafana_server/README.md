# grafana_server

Instala e configura o Grafana a partir do repositório oficial em Ubuntu 22.04, testado e validado via Molecule/Docker.

## Requisitos

- Ubuntu 22.04 (jammy)
- Ansible >= 2.14
- Acesso de rede de saída para `apt.grafana.com`

## Variáveis da role

| Variável                 | Padrão                                       | Descrição                                                                                                                                                         |
| ------------------------ | -------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `grafana_admin_user`     | `"admin"`                                    | Usuário administrador do Grafana                                                                                                                                  |
| `grafana_admin_password` | `"admin"`                                    | Senha do administrador. **Alterar em produção** via Ansible Vault — o valor padrão é o mesmo do instalador oficial do Grafana e não deve ser mantido em uso real. |
| `grafana_http_port`      | `3000`                                       | Porta HTTP do Grafana                                                                                                                                             |
| `grafana_domain`         | `"localhost"`                                | Domínio usado na configuração interna do Grafana                                                                                                                  |
| `grafana_root_url`       | `"%(protocol)s://%(domain)s:%(http_port)s/"` | URL raiz, no formato aceito pelo `grafana.ini`                                                                                                                    |

## Observações técnicas

- O serviço `grafana-server` usa `Type=simple` no systemd, então, diferente do Zabbix Server, não sofre do mesmo tipo de bug de leitura de PID file — não há workaround especial necessário aqui.
- Configuração gerenciada via template em `/etc/grafana/grafana.ini` — qualquer edição manual nesse arquivo é sobrescrita na próxima execução da role.

## Exemplo de uso

```yaml
- hosts: monitoring_servers
  become: true
  vars:
      grafana_admin_password: "{{ vault_grafana_admin_password }}"
  roles:
      - grafana_server
```

## Testando com Molecule

```bash
cd grafana_server
molecule test
molecule converge
molecule verify
```

## Autor

Ettory Martins — _Site Reliability Engineer_
[github.com/ettory-automation](https://github.com/ettory-automation)

## Licença

Este projeto é licenciado sob a [PolyForm Strict License 1.0.0](./LICENSE).
