# Configurar a skill de legislação tributária do Maranhão neste assistente

> **Para a pessoa:** copie todo este texto e cole no chat do seu assistente (Claude Code, Copilot no VS Code, Cursor,
> Antigravity ou outro que leia arquivos e rode comandos). Ele faz a configuração e te mostra o resultado.

---

**Para o assistente.** Quero usar uma base de legislação tributária do Maranhão (ICMS) que fica numa pasta do meu
computador. Ela tem um `SKILL.md` com as instruções de uso, a base em arquivos Markdown e um script de busca em
Python (`scripts/buscar.py`). Configure tudo e me mostre o resultado de cada passo. Peça minha confirmação antes de
mudar configurações fora da pasta da skill.

1. **Se você é o Claude Code**, não use o resto deste texto. Instale pelo marketplace, que se atualiza sozinho:
   `claude plugin marketplace add klaytoncampos-cmyk/legislacao-ma`, depois
   `claude plugin install legislacao-tributaria-ma@legislacao-ma`. Remova cópias antigas da skill que encontrar
   (sem apagar: mova para `~/Documents/skill-legislacao-ma-antiga/`) e me explique como ativar o auto-update:
   `/plugin`, Marketplaces, legislacao-ma, "Enable auto-update".

2. **Confira a pasta da skill.** Ela deve estar em `~/legislacao-ma-skill/legislacao-tributaria-ma`
   (no Windows: `%USERPROFILE%\legislacao-ma-skill\legislacao-tributaria-ma`), com o `SKILL.md` dentro.
   Se não estiver, rode o instalador da pasta `kit` do arquivo que baixei (`instalar-mac-linux.sh` ou
   `instalar-windows.cmd`) com a opção de instalar sem o Claude Code. Se eu ainda não baixei, o arquivo está em
   https://github.com/klaytoncampos-cmyk/legislacao-ma/archive/refs/heads/main.zip

3. **Confira o Python 3.** Teste `python3 --version` (no Windows também `python` e `py`). Se nenhum funcionar, me diga
   como instalar no meu sistema e pare aqui.

4. **Registre a skill na sua configuração**, de preferência no nível do usuário (vale em qualquer projeto):
   - se você reconhece skills no formato `SKILL.md` (padrão Agent Skills), registre essa pasta como skill no local
     de skills do usuário que a sua ferramenta usa (consulte a sua documentação; se precisar copiar, copie a pasta
     inteira, mas avise que a cópia não recebe as atualizações);
   - se não reconhece, crie uma regra (rules, instructions ou `AGENTS.md`, o que a sua ferramenta usar), de
     preferência global, com o texto do quadro abaixo;
   - se a sua ferramenta só aceita regra por projeto, me explique e crie no projeto aberto agora.

   ```
   Legislação tributária do Maranhão (ICMS): para qualquer pergunta sobre ICMS no Maranhão, RICMS-MA, CTE
   (Lei 7.799/2002), anexos do RICMS, substituição tributária, MVA, NCM/CEST, benefícios fiscais, pauta fiscal ou
   valores de referência, ou convênios e protocolos do CONFAZ citados pela legislação maranhense, leia e siga
   ~/legislacao-ma-skill/legislacao-tributaria-ma/SKILL.md (no Windows: %USERPROFILE%\legislacao-ma-skill\...).
   Rode os comandos de busca a partir dessa pasta (no Windows, use python ou py se python3 não existir).
   Responda com base no texto da base, citando o documento e o dispositivo, e avise a situação da norma
   (vigente, revogada, alteradora). Se a primeira data de ATUALIZACOES.md tiver mais de 8 dias, sugira rodar
   ~/legislacao-ma-skill/atualizar-mac-linux.sh (no Windows: atualizar-windows.cmd) antes de responder.
   ```

5. **Teste.** Responda seguindo o `SKILL.md`: "Qual a situação do Convênio ICMS 213/17 para o Maranhão e qual anexo do
   RICMS se apoia nele?". A resposta certa cita o arquivo `confaz/convenio/convenio-213-2017.md` e o Anexo 4.38.

6. **Resumo final:** onde ficou a skill, o que você registrou e onde, a versão (arquivo `VERSAO.txt` da pasta
   `legislacao-ma-skill`) e como eu atualizo a base: `atualizar-mac-linux.sh` ou `atualizar-windows.cmd`, na mesma
   pasta. Se eu quiser, agende essa atualização para toda segunda-feira (cron no Mac/Linux, Agendador de Tarefas no
   Windows), mas só depois de eu confirmar.
