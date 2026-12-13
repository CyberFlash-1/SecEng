# Elasticsearch Active Directory Authentication over LDAPS

## Goal
Let users sign in to Elasticsearch and Kibana with Active Directory accounts over encrypted LDAP, with roles assigned by AD group.

## Architecture
```
User --> Kibana --> Elasticsearch (es01, es02, es03) --LDAPS 636--> Domain Controller
```

| AD group | Elastic role |
|---|---|
| Admin group | `superuser` |
| Reader group | `viewer` |

## Prerequisites
- A 3-node Elasticsearch Docker Compose cluster
- A domain controller with a Server Authentication certificate
- A trial or Platinum-level Elastic license (the Active Directory realm is not in the free Basic tier)

## Files
| File | Purpose |
|---|---|
| [scripts/New-ElasticAdObjects.ps1](scripts/New-ElasticAdObjects.ps1) | Creates the bind account and security groups |
| [docker-compose.ldap.yml](docker-compose.ldap.yml) | Compose override that adds the AD realm |
| [.env.example](.env.example) | Variables to add to your `.env` |
| [requests/role-mappings.txt](requests/role-mappings.txt) | Dev Tools requests that map AD groups to roles |

## Steps
1. Create the bind account (no Domain Admin rights) and the two groups.
2. Export the CA certificates (never a private key) as Base-64 `.cer` files. With multiple CAs, combine them root first:
   `Get-Content root-ca.cer, issuing-ca.cer | Set-Content ldap-certs\ca-chain.pem`
3. Test port 636: `docker exec es01 bash -c "echo > /dev/tcp/<DC_IP>/636 && echo port 636 open"`
4. Fill in the placeholders in the Compose file and add the variables to `.env`.
5. Deploy:
   `docker compose -f docker-compose.yml -f docker-compose.fleet.yml -f docker-compose.ldap.yml up -d es01 es02 es03`
6. Check the logs: `docker logs es01 --tail 200 | grep -i -E "ldap|active_directory|keystore|ssl"`
7. Apply the role mappings.

## Validation
```
curl --cacert <ES_HTTP_CA> -u "<TEST_USER>@<AD_DOMAIN>" "https://<ES_HOST>:9200/_security/_authenticate?pretty"
```
Expect realm `ad1` and the mapped roles. Then sign in to Kibana with the same account.

<!-- Add your screenshots to the screenshots folder and link them here -->

## Security Decisions
- LDAPS with the CA chain, so credentials are encrypted and the DC is verified
- A low-privilege bind account, with its password loaded into the Elasticsearch keystore
- Access granted only through mapped AD groups
- The built-in `elastic` account kept as break-glass access

## Possible Improvements
- Use a custom admin role in place of `superuser`
- Use Docker secrets in place of an environment variable for the bind password
- Set a rotation schedule for the bind account password
