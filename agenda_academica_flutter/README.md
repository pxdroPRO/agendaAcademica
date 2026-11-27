# Agenda Acadêmica

Aplicativo mobile desenvolvido em Flutter para ajudar estudantes a registrar, organizar e acompanhar tarefas acadêmicas, como trabalhos, provas, leituras e atividades.

## Objetivo
Oferecer ao estudante uma ferramenta simples para organizar compromissos acadêmicos por disciplina, prazo e prioridade, acompanhando o que está pendente e o que já foi concluído.

## Tecnologias
- Flutter e Dart
- SQLite (`sqflite`) para persistência local das tarefas
- Shared Preferences para guardar preferências simples (tema e nome)
- Material 3 para a interface

## Funcionalidades principais
1. **Cadastro e validação:** formulário de entrada e formulário de tarefas com validação dos campos obrigatórios.
2. **Gerenciamento de tarefas:** criar, listar, editar, excluir e marcar tarefas como concluídas.
3. **Organização acadêmica:** disciplina, descrição, data de entrega e prioridade (baixa, média ou alta).
4. **Acompanhamento:** painel inicial com quantidade de tarefas pendentes e concluídas e visualização das próximas tarefas.
5. **Personalização:** perfil básico e alternância entre tema claro e escuro.

## Persistência
As tarefas são armazenadas em banco SQLite local no dispositivo. O nome e a preferência de tema são guardados com Shared Preferences. Os dados não são sincronizados com servidor ou nuvem.

## Como executar
É necessário ter Flutter instalado e um dispositivo/emulador Android configurado:
```bash
flutter pub get
flutter run
```

## Como gerar o APK pelo GitHub
O workflow `.github/workflows/build-apk.yml` executa a compilação no GitHub Actions. Depois de enviar os arquivos para a branch `main` (ou `master`), abra a aba **Actions**, selecione **Gerar APK Android** e aguarde a execução. O APK fica disponível em **Artifacts** ao final da execução.

## Integrantes
- Integrante Pedro Henrique Guedes
- Integrante Maria Eduarda Alves

## Observação acadêmica
A tela de entrada é demonstrativa: valida os campos localmente e não implementa autenticação real em servidor. O aplicativo é destinado ao uso local no dispositivo.
