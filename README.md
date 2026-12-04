# test-muse — CRUD de usuários em Ruby

API REST de usuários feita em Ruby puro, sem gems externas. Os dados ficam
salvos em `data/users.json`.

## Rodar

```bash
ruby app.rb
# servidor em http://localhost:4567
# outra porta: ruby app.rb 8080
```

Abra http://localhost:4567 no navegador para usar a interface web
(formulário para criar/editar, lista, excluir) — ela consome a mesma API.

Requer apenas Ruby 3.0+ (usa `webrick`, que vem na stdlib).

## Endpoints

| Método | Rota | Descrição |
| ------ | ---- | --------- |
| GET | `/health` | Retorna `{"status":"ok"}` |
| GET | `/users` | Lista todos os usuários |
| GET | `/users/:id` | Mostra um usuário |
| POST | `/users` | Cria um usuário |
| PUT | `/users/:id` | Atualiza um usuário |
| DELETE | `/users/:id` | Remove um usuário |

## Exemplos

```bash
# criar
curl -X POST localhost:4567/users \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ana","email":"ana@ex.com","age":30}'

# listar
curl localhost:4567/users

# mostrar
curl localhost:4567/users/1

# atualizar
curl -X PUT localhost:4567/users/1 \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ana Silva"}'

# remover
curl -X DELETE localhost:4567/users/1
```

## Regras

- `name` e `email` são obrigatórios; o e-mail precisa ser válido e único.
- `age`, quando informado, precisa ser um inteiro positivo.

## Testes

```bash
ruby -Itest test/test_user_store.rb
```

## Estrutura

```
app.rb                 # servidor HTTP (WEBrick), rotas e interface
public/index.html      # interface web (formulário + lista de usuários)
lib/user.rb            # modelo User e validações
lib/user_store.rb      # persistência em JSON (data/users.json)
test/test_user_store.rb # testes com Minitest
```
