# 🛒 +DevsEcomm

Aplicativo de e-commerce desenvolvido em **Flutter**, com autenticação, catálogo de produtos, carrinho de compras e analytics via Firebase.

---

## 📱 Funcionalidades

| Funcionalidade | Descrição |
|----------------|-----------|
| 🔐 **Login** | Autenticação com e-mail e senha via API REST |
| 📝 **Cadastro** | Criação de conta com validação de senha forte |
| 🏠 **Home** | Carrossel de imagens, categorias e produtos em destaque |
| 📦 **Produtos por categoria** | Lista de produtos filtrados por categoria e marca |
| 👁️ **Detalhes do produto** | Modal bottom sheet com descrição e opção de adicionar ao carrinho |
| 🛒 **Carrinho** | Adicionar, remover e alterar quantidade de produtos |
| 📊 **Analytics** | Eventos do Firebase Analytics (login, cadastro, add_to_cart, view_cart, view_item, view_item_list) |

---

## 🏗️ Arquitetura

O projeto utiliza **Provider** para gerenciamento de estado, organizado por features:

```
lib/
├── main.dart                          # Ponto de entrada + Firebase init
├── routes.dart                        # Rotas nomeadas do app
├── firebase_options.dart              # Configuração do Firebase
├── features/
│   ├── login/                         # Autenticação
│   │   ├── controllers/               # LoginController
│   │   ├── model/                     # User model
│   │   ├── pages/                     # LoginPage
│   │   └── service/                   # AuthService (Dio)
│   ├── signup/                        # Cadastro de usuário
│   │   ├── controllers/               # SignupController
│   │   ├── model/                     # Cadastro, RegisterResponse
│   │   ├── pages/                     # SignupPage
│   │   └── service/                   # CadastroService (Dio)
│   ├── home/                          # Tela inicial e produtos
│   │   ├── controllers/               # HomeController, ProductsByCategoryController
│   │   ├── models/                    # Product, Category
│   │   └── pages/                     # HomePage, ProductsByCategoryPage, widgets/
│   ├── cart/                          # Carrinho de compras
│   │   ├── controllers/               # CartController
│   │   └── page/                      # CartPage
│   └── recover/                       # Recuperação de senha
├── shared/
│   ├── Analytics/App_Analytics.dart   # Eventos do Firebase Analytics
│   ├── exceptions/auth_exception.dart # Exceções de autenticação
│   ├── widget/                        # Componentes reutilizáveis (botões, campos, etc.)
│   ├── app_colors.dart                # Paleta de cores
│   ├── app_text_style.dart            # Estilos de texto
│   └── mocks.dart                     # Dados mock para testes
```

---

## 🔌 API

O app consome uma API REST hospedada no Railway:

```
Base URL: https://api-production-c0289.up.railway.app/api/v1
```

### Endpoints utilizados

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| `POST` | `/auth/register` | Cria uma nova conta |
| `POST` | `/auth/login` | Autentica um usuário |

### Exemplo de requisição de cadastro

```json
{
  "name": "João Silva",
  "email": "joao@email.com",
  "password": "Senha@123",
  "confirmPassword": "Senha@123",
  "acceptedTerms": true
}
```

### Resposta de sucesso

```json
{
  "user": {
    "id": "uuid",
    "name": "João Silva",
    "email": "joao@email.com",
    "createdAt": "2026-10-14T00:27:19.493Z"
  },
  "tokens": {
    "accessToken": "jwt_token",
    "tokenType": "Bearer",
    "expiresIn": 604800
  }
}
```

### Regras de senha

- Mínimo de **6 caracteres**
- Pelo menos **1 letra maiúscula**
- Pelo menos **1 letra minúscula**
- Pelo menos **1 caractere especial** (`!@#$%^&*(),.?":{}|<>`)

---

## 📊 Firebase Analytics

Eventos implementados via `AppAnalytics` (singleton):

| Evento | Onde dispara | Parâmetros |
|--------|-------------|------------|
| `button_click` | Botão "Entrar" no login | `button_name`, `screen_name` |
| `view_item_list` | Carregar produtos por categoria | `item_list_name`, `items[]` |
| `view_item` | Clicar em um produto (antes do modal) | `item_id`, `item_name`, `item_brand`, `item_category`, `price`, `currency`, `item_list_name` |
| `add_to_cart` | Adicionar/incrementar produto no carrinho | `currency`, `value`, `items[]` com `quantity` |
| `view_cart` | Abrir tela do carrinho | `currency`, `value` (total), `items[]` |

### DebugView (tempo real)

```bash
# Ativar debug mode no dispositivo Android
adb shell setprop debug.firebase.analytics.app com.example.flutter_application_1

# Ver eventos em tempo real no console:
# https://console.firebase.google.com/project/moredevs-ecommerce-app/analytics/debugview
```

---

## 🛠️ Tecnologias

| Tecnologia | Uso |
|------------|-----|
| **Flutter** | Framework mobile |
| **Provider** | Gerenciamento de estado |
| **Dio** | Cliente HTTP para API |
| **Firebase Core / Analytics** | Inicialização e analytics |
| **Firebase Remote Config** | Configurações remotas |
| **flutter_native_splash** | Splash screen nativa |
| **animated_snack_bar** | Notificações animadas |
| **skeletonizer** | Efeito de loading (skeleton) |
| **dropdown_search** | Dropdown com busca |

---

## 🚀 Como executar

### Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versão estável)
- Android Studio / VS Code com extensões Flutter
- Dispositivo Android físico ou emulador

### Passos

```bash
# 1. Clonar o repositório
git clone <url-do-repositorio>
cd ecommerce-flutter

# 2. Instalar dependências
flutter pub get

# 3. Verificar dispositivos conectados
flutter devices

# 4. Rodar o app (full restart para Firebase)
flutter run -d <device-id>
```

> ⚠️ **Importante:** Após adicionar/modificar a inicialização do Firebase, faça um **full restart** (pare e rode novamente), não apenas hot restart.

### Configuração do Firebase

- `android/app/google-services.json` — configuração do Android
- `lib/firebase_options.dart` — opções geradas pelo FlutterFire CLI

---

## 📦 Build

```bash
# APK de debug
flutter build apk --debug

# APK de release
flutter build apk --release

# AppBundle para Play Store
flutter build appbundle --release
```

---

## 🧪 Testes

```bash
# Rodar testes
flutter test

# Analisar código (lint)
flutter analyze
```

---

## 📝 Notas de desenvolvimento

- O projeto usa **Português (BR)** como idioma principal
- Nomes de variáveis e métodos seguem `camelCase`
-Controllers extends `ChangeNotifier` e usam `notifyListeners()`
- Services usam `Dio` com `baseUrl` configurada e tratamento de erros via `AuthException`

---

## 👨‍💻 Autor

**+DevsEcomm** — Projeto de e-commerce desenvolvido com Flutter.

---

## 📄 Licença

Este projeto é privado (`publish_to: 'none'`). Uso apenas educacional.
