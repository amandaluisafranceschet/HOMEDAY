# HomeDay — Sua casa, todos os dias

PWA responsivo em português, com identidade lavanda. Versão 1.1. Sem compilação, npm ou App Store. Modo local para experimentar; modo nuvem para compartilhar com Rafael.

## 1. GitHub: publicar
1. Extraia o ZIP. Crie um repositório novo chamado `homeday`, separado do acadêmico.
2. Faça upload dos arquivos **de dentro** da pasta HomeDay na raiz do repositório, incluindo `.nojekyll`, os ícones e todos os arquivos JS. Confirme o commit.
3. Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: main → /(root) → Save.
4. Copie o endereço publicado. Normalmente `https://SEU-USUARIO.github.io/homeday/`.

Atenção: alguns planos do GitHub Pages exigem repositório público. O código inclui os primeiros nomes e o catálogo doméstico personalizado. Se não quiser publicar essas informações, use hospedagem que aceite repositório privado. Não publique senhas, convites, backups nem registros reais. Documentação: https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site

## 2. Supabase: sincronizar
1. Acesse https://supabase.com/dashboard e crie um projeto novo. Guarde a senha do banco em segurança, sem colocá-la no código.
2. SQL Editor → New query. Abra o arquivo `supabase.sql`, copie **todo** o conteúdo, cole no editor e clique Run. Isso cria as tabelas, regras RLS e funções de convite.
3. Encontre a URL do projeto e a chave **pública** (`sb_publishable_...` ou `anon` legada, se disponível), na área Connect ou Settings → API Keys.
4. No GitHub, edite `config.js` pelo lápis e preencha:

```js
window.HOMEDAY_CONFIG = {
  url: "https://SEU-PROJETO.supabase.co",
  key: "SUA_CHAVE_PUBLICA"
};
```

**NUNCA** use a chave `service_role`, `sb_secret_...`, senha do banco ou token de sessão. A chave pública pode estar no cliente porque o login e as regras RLS protegem os dados. Confirme o commit.
5. Authentication → URL Configuration: configure Site URL e Redirect URLs com o endereço exato do GitHub Pages, incluindo a barra final. Mantenha login por e-mail/senha e confirmação de e-mail habilitados. Caso e-mails de confirmação não sejam entregues, confira as restrições do serviço padrão e configure um SMTP próprio se necessário.
6. Reabra a página publicada. Se ainda aparecer Modo local, recarregue após a publicação. Não registre dados reais no modo local antes de configurar a nuvem: a migração não é automática.

Docs: https://supabase.com/docs/guides/getting-started/api-keys e https://supabase.com/docs/guides/database/secure-data

## 3. Amanda e Rafael: duas contas, uma casa
1. Amanda entra no endereço, toca Criar uma conta, seleciona Amanda, usa seu e-mail e uma senha forte (mínimo de 8 caracteres). Confirma o e-mail se solicitado e entra.
2. Amanda toca **Criar casa Amanda & Rafael** uma única vez.
3. Em Ajustes, copia o código de convite e envia ao Rafael em particular.
4. Rafael abre a mesma URL, cria sua conta com perfil Rafael, confirma o e-mail e entra. Cola o convite em **Entrar em uma casa**. Não deve criar outra casa.
5. O convite é invalidado após o uso e a casa aceita até dois membros. Ambos podem editar os dados compartilhados.
6. Teste: Amanda adiciona um produto, Rafael atualiza pelo botão superior e verifica. Rafael marca uma tarefa e Amanda verifica. Atualizações automáticas ocorrem aproximadamente a cada 12 segundos com o app aberto, sem edição ativa. Gravações concorrentes usam controle de versão e novas tentativas.

## 4. Instalação
- iPhone/iPad: abra a URL no Safari → Compartilhar → Adicionar à Tela de Início → Abrir como App da Web (se aparecer) → Adicionar. Faça login pelo ícone, se necessário.
- Android: abra a mesma URL no Chrome → menu ⋮ → Instalar app ou Adicionar à tela inicial → confirme. Entre com a conta Rafael.
- Computador: abra a URL no navegador; instalação é opcional.

Apple: https://support.apple.com/en-lamr/guide/iphone/iphea86e5236/ios
Android: https://support.google.com/chrome/answer/9658361

## 5. Módulos
- Tarefas: catálogo por ambiente, métodos alternativos, tarefas extras, programação semanal/diária/quinzenal/mensal, responsáveis, checks por dia, dispensar/adiar e relatório semanal. A rotina diária inicial está sem responsáveis por escolha: atribuam em Rotina semanal. Inclui alimentação e água dos pets e chuveiros com calcário.
- Mercado: catálogo expansível, pesquisa, categorias, marcas, quantidades, lista atual, histórico e reutilização. Finalizar arquiva os comprados e mantém os demais. Sem estoque. Finalize a compra e informe data, estabelecimento, total e forma de pagamento; valores não informados permanecem em aberto.
- Agenda: compromissos com data, horário, responsável, local e observações; exibe contas, manutenções agendadas e próximos cuidados dos pets.
- Contas e despesas: aluguel, luz, condomínio, internet, celulares, formatura, MedCurso e cartões; valores e vencimentos editáveis, marcação de pagamento, novas contas. Compras de mercado e farmácia aparecem automaticamente pelo histórico, sem duplicar lançamentos.
- Cardápio: seis refeições por dia, visão semanal, copiar semana, receitas próprias, favoritas, sugestões por categoria/tempo, delivery e ingredientes na lista de compras.
- Pets: perfis, peso, registros de banho, vacina, consultas, cuidados e próximas datas.
- Manutenção: carro, moto, ar-condicionado, eletrodomésticos, robô, reparos, status, data, próxima data, quilometragem, prestador e observações.

## 6. Limites e segurança
- O projeto Supabase e o site ainda precisam ser configurados e testados com as duas contas reais. Não é APK/IPA nativo.
- Lembretes aparecem dentro da agenda; não há notificações push em segundo plano, controle direto do robô, Google Agenda, anexos de fotos/documentos ou IA externa. As sugestões de receitas vêm do catálogo, que vocês podem expandir.
- O modo local salva no navegador; a nuvem exige internet para ler/gravar. Não existe fila de alterações offline. O service worker guarda a interface, não dados privados. Dados locais não são importados automaticamente para a nuvem.
- Banco usa um documento JSON compartilhado com controle otimista de versão. Adequado para dois usuários e volume doméstico moderado. Para anexos/grande volume, migrar para tabelas normalizadas/Storage.
- Mudanças de programação têm data de vigência; o histórico anterior é preservado. Editar nomes no catálogo pode mudar a exibição histórica. Contas anteriores com dados registrados ficam salvas; meses não preenchidos podem refletir o modelo atual. O relatório semanal é calculado ao abrir, não enviado automaticamente.
- O login e RLS limitam o acesso aos membros da casa. Não guarde senhas bancárias, números completos de cartões ou dados médicos confidenciais. O convite pode ser trocado, mas isso não remove membros atuais.
- Em Ajustes, exporte backup JSON e guarde em local privado. Restauração por arquivo disponível apenas no modo local.
- Antes de registrar dados reais, teste também uma terceira conta sem convite (não deve conseguir ler a casa) e gravações simultâneas. Testes reais de segurança e sincronização dependem do projeto configurado.

## 7. Arquivos e teste local
`index.html` estrutura; `style.css` visual; `seed.js` catálogos; `app.js` lógica; `config.js` conexão; `supabase.sql` banco; `manifest.webmanifest`, `sw.js` e ícones para PWA; `.nojekyll` para Pages.

Sem publicar: na pasta HomeDay, execute `python -m http.server 8000` e abra http://localhost:8000. Funciona em modo local com os campos de config.js vazios. Para atualizar, substitua os arquivos no GitHub e incremente o nome CACHE no sw.js quando necessário.

## 8. Farmácia e despesas (versão 1.1)
- Na tela inicial, abra **Farmácia**. Use **+ Produto** ou **Importar lista** para colar vários itens, um por linha. O catálogo pessoal fica nos dados da casa e não no código do site. Não envie ao GitHub o arquivo privado da lista de farmácia. Importe uma única vez, depois de configurar a casa compartilhada. Ambos os membros da casa podem ver esses itens.
- Confirme os nomes, apresentações e concentrações dos medicamentos na embalagem ou receita antes de comprar. O aplicativo não prescreve, recomenda combinações nem controla doses.
- Escolha os itens, ajuste quantidades, marque os comprados e toque **Finalizar compra**. Informe o total da nota, a data, estabelecimento e pagamento. Mercado funciona da mesma maneira. A compra fica no histórico e aparece automaticamente em Contas e despesas, sem lançar novamente.
- Se não quiser registrar os itens, em Histórico use **+ Compra rápida**. É possível corrigir ou excluir compras já arquivadas; o relatório financeiro acompanha a mudança.
- Compras marcadas como **Crédito — incluído na fatura** aparecem no subtotal de compras, mas não no total combinado de contas e compras fora da fatura. Registre a fatura mensal no mês correto. Compras com forma de pagamento desconhecida ficam separadas do total combinado até a correção. Totais sem valor informado não são estimados.
- Atualização da versão 1.0: preserve seu config.js se já configurou o Supabase; substitua os arquivos do site pelos da versão 1.1. Não precisa recriar o banco; o novo código reconhece o documento anterior e adiciona a categoria Farmácia sem apagar dados. Não publique os backups nem o catálogo privado.
