import '../features/revisoes/itens_sugeridos.dart';
import '../models/lembrete.dart';
import '../models/media_manual.dart';
import '../models/veiculo.dart';
import '../theme/app_colors.dart';

/// Idiomas do app.
enum Idioma { pt, en, es }

extension IdiomaX on Idioma {
  /// Nome do idioma no próprio idioma (para o seletor).
  String get nomeNativo => switch (this) {
    Idioma.pt => 'Português',
    Idioma.en => 'English',
    Idioma.es => 'Español',
  };

  /// Código de locale para formatação de data/número.
  String get localeData => switch (this) {
    Idioma.pt => 'pt_BR',
    Idioma.en => 'en_US',
    Idioma.es => 'es_ES',
  };
}

/// Textos do app em Português, Inglês e Espanhol. Fonte única de tudo que é
/// "nativo" do app (não depende do usuário). Trocar o idioma = trocar a
/// instância via `stringsProvider` (ver prefs.dart).
///
/// Convenção: getters para textos fixos; métodos para os que têm valor no meio.
class AppStrings {
  const AppStrings(this.idioma);

  final Idioma idioma;

  String _s(String pt, String en, String es) => switch (idioma) {
    Idioma.pt => pt,
    Idioma.en => en,
    Idioma.es => es,
  };

  // ───────────────────────────── genéricos ─────────────────────────────
  String get salvar => _s('Salvar', 'Save', 'Guardar');
  String get cancelar => _s('Cancelar', 'Cancel', 'Cancelar');
  String get excluir => _s('Excluir', 'Delete', 'Eliminar');
  String get alterar => _s('alterar', 'change', 'cambiar');
  String get limpar => _s('Limpar', 'Clear', 'Limpiar');
  String get limparTudo => _s('Limpar tudo', 'Clear all', 'Limpiar todo');
  String get limparAbastecimentosTitulo =>
      _s('Limpar abastecimentos', 'Clear fill-ups', 'Limpiar cargas');
  String get limparAbastecimentosMsg => _s(
    'Excluir TODOS os abastecimentos deste carro?',
    'Delete ALL fill-ups for this car?',
    '¿Eliminar TODAS las cargas de este auto?',
  );
  String get limparHistoricoTitulo =>
      _s('Limpar histórico', 'Clear history', 'Limpiar historial');
  String get limparHistoricoMsg => _s(
    'Excluir TODO o histórico de revisões deste carro?',
    'Delete ALL service history for this car?',
    '¿Eliminar TODO el historial de revisiones de este auto?',
  );
  String get nadaEncontrado =>
      _s('Nada encontrado.', 'Nothing found.', 'Nada encontrado.');
  String nadaEncontradoPara(String termo) => _s(
    'Nada encontrado para "$termo".',
    'Nothing found for "$termo".',
    'Nada encontrado para "$termo".',
  );
  String get carregando => _s('Carregando…', 'Loading…', 'Cargando…');

  // ───────────────────────────── home ─────────────────────────────
  String get oQueRegistrar => _s(
    'O que você quer registrar?',
    'What do you want to log?',
    '¿Qué quieres registrar?',
  );
  String get cadastrarMeuCarro =>
      _s('Cadastrar meu carro', 'Add my car', 'Registrar mi auto');
  String get busquePelaFipe => _s(
    'Busque pela tabela FIPE (marca, modelo, ano)',
    'Look it up by make, model and year',
    'Búscalo por marca, modelo y año',
  );
  String get adicionarCarro => _s('Adicionar carro', 'Add car', 'Agregar auto');

  // botões redondos (home)
  String get catRevisoes => _s('Revisões', 'Service', 'Revisiones');
  String get catFipe => _s('Minha FIPE', 'My value', 'Mi valor');
  String get catCalibragem => _s('Calibragem', 'Tire pressure', 'Presión');
  String get catLembretes => _s('Lembretes', 'Reminders', 'Recordatorios');

  // stats do cabeçalho

  // seletor do modo de exibição do topo (home)
  String get modoGrade => _s('Grade', 'Grid', 'Cuadrícula');
  String get modoAtencao => _s('Atenção', 'Attention', 'Atención');
  // layout "Atenção" (home): só o que pede ação
  String atencaoTitulo(int n) => n == 0
      ? _s('Tudo em dia', 'All up to date', 'Todo al día')
      : n == 1
          ? _s('Uma coisa pede atenção', 'One thing needs attention',
              'Una cosa requiere atención')
          : _s('$n coisas pedem atenção', '$n things need attention',
              '$n cosas requieren atención');
  String get atencaoTudoOk => _s(
      'Nenhum alerta. Tudo certo com o carro.',
      'No alerts. The car is all set.',
      'Sin alertas. Todo está bien con el auto.');
  String get precisaAtencao => _s('Precisa de atenção', 'Needs attention',
      'Requiere atención');
  String get revisaoVencida =>
      _s('Revisão vencida', 'Service overdue', 'Revisión vencida');
  String get emDia => _s('em dia', 'up to date', 'al día');

  // ───────────────────────────── config ─────────────────────────────
  String get configuracoes => _s('Configurações', 'Settings', 'Configuración');
  String get secaoConta =>
      _s('Conta e sincronização', 'Account & sync', 'Cuenta y sincronización');
  String get secaoAparencia => _s('Aparência', 'Appearance', 'Apariencia');
  String get secaoNotificacoes =>
      _s('Notificações', 'Notifications', 'Notificaciones');
  String get secaoSobre => _s('Sobre', 'About', 'Acerca de');
  String get secaoIdioma => _s('Idioma', 'Language', 'Idioma');

  // ───────────────────────────── backup ─────────────────────────────
  String get secaoBackup => _s('Backup', 'Backup', 'Copia de seguridad');
  String get backupResumo => _s(
    'Salve um arquivo com todos os seus dados e restaure quando quiser — mesmo sem nuvem.',
    'Save a file with all your data and restore it anytime — even without the cloud.',
    'Guarda un archivo con todos tus datos y restáuralo cuando quieras — incluso sin la nube.',
  );
  String get exportarBackup =>
      _s('Exportar', 'Export', 'Exportar');
  String get importarBackup =>
      _s('Importar', 'Import', 'Importar');
  String get importando => _s('Importando…', 'Importing…', 'Importando…');
  String backupImportadoN(int n) => _s(
    n == 0
        ? 'Backup lido — nada novo para adicionar.'
        : n == 1
        ? 'Backup importado: 1 item novo adicionado.'
        : 'Backup importado: $n itens novos adicionados.',
    n == 0
        ? 'Backup read — nothing new to add.'
        : n == 1
        ? 'Backup imported: 1 new item added.'
        : 'Backup imported: $n new items added.',
    n == 0
        ? 'Copia leída — nada nuevo para añadir.'
        : n == 1
        ? 'Copia importada: 1 elemento nuevo.'
        : 'Copia importada: $n elementos nuevos.',
  );
  String get backupInvalido => _s(
    'Esse arquivo não parece um backup do CarLog.',
    "That file doesn't look like a CarLog backup.",
    'Ese archivo no parece una copia de CarLog.',
  );
  String get backupFalhou => _s(
    'Não foi possível ler o arquivo.',
    "Couldn't read the file.",
    'No se pudo leer el archivo.',
  );
  String get tema => _s('Tema', 'Theme', 'Tema');
  String nomeTema(TemaApp tema) => switch (tema) {
    TemaApp.colheita => _s('Colheita', 'Harvest', 'Cosecha'),
    TemaApp.mata => _s('Mata', 'Forest', 'Bosque'),
  };
  String get tamanhoFonte =>
      _s('Tamanho da fonte', 'Font size', 'Tamaño de fuente');
  String get valeAppInteiro => _s(
    'Vale para o app inteiro.',
    'Applies to the whole app.',
    'Vale para toda la app.',
  );
  String get fonteMenor => _s('Menor', 'Smaller', 'Menor');
  String get fonteNormal => _s('Normal', 'Normal', 'Normal');
  String get fonteMaior => _s('Maior', 'Larger', 'Mayor');
  String get fonteMax => _s('Máx.', 'Max', 'Máx.');
  String get entrarSincronizar => _s(
    'Entre para sincronizar seus dados entre aparelhos.',
    'Sign in to sync your data across devices.',
    'Inicia sesión para sincronizar tus datos entre dispositivos.',
  );
  String get entrarComGoogle =>
      _s('Entrar com Google', 'Sign in with Google', 'Entrar con Google');
  String get naoConsegiuEntrar => _s(
    'Não foi possível entrar.',
    "Couldn't sign in.",
    'No se pudo iniciar sesión.',
  );
  String get conectado => _s('Conectado', 'Connected', 'Conectado');
  String get sair => _s('Sair', 'Sign out', 'Salir');
  String get dadosNesteAparelho => _s(
    'Dados salvos neste aparelho',
    'Data saved on this device',
    'Datos guardados en este dispositivo',
  );
  String get nuvemEmBreve => _s(
    'A sincronização na nuvem com login Google entra numa próxima versão. Por enquanto, tudo fica salvo localmente.',
    'Cloud sync with Google sign-in is coming in a future version. For now, everything is saved locally.',
    'La sincronización en la nube con Google llegará en una versión futura. Por ahora, todo se guarda localmente.',
  );
  String get avisarVencimentos => _s(
    'Avisar sobre vencimentos e revisão',
    'Alert about due dates and service',
    'Avisar de vencimientos y revisión',
  );
  String get avisarVencimentosSub => _s(
    'Notifica no dia (e 3 dias antes) dos lembretes e quando a próxima revisão se aproxima.',
    'Notifies on the day (and 3 days before) of reminders and when the next service is near.',
    'Notifica el día (y 3 días antes) de los recordatorios y cuando la próxima revisión se acerca.',
  );
  String get permissaoNegada => _s(
    'Permissão negada. Ative as notificações do CarLog nos ajustes do Android.',
    'Permission denied. Enable CarLog notifications in Android settings.',
    'Permiso denegado. Activa las notificaciones de CarLog en los ajustes de Android.',
  );
  String get appTagline =>
      _s('O diário do seu carro', 'Your car diary', 'El diario de tu auto');

  // ───────────────────────────── abastecimento ─────────────────────────────
  String get abastecer => _s('Abastecer', 'Add fill-up', 'Cargar');
  String get abastecimento => _s('Abastecimento', 'Fill-up', 'Carga');
  String get semAbastecimento =>
      _s('Nenhum abastecimento ainda', 'No fill-ups yet', 'Sin cargas todavía');
  String get semAbastecimentoSub => _s(
    'Toque em "Abastecer" para registrar litros, preço e odômetro. Com dois tanques cheios o app já calcula sua média.',
    'Tap "Add fill-up" to log liters, price and odometer. With two full tanks the app computes your mileage.',
    'Toca "Cargar" para registrar litros, precio y odómetro. Con dos tanques llenos la app calcula tu consumo.',
  );
  String get precoLitro =>
      _s('Preço / litro', 'Price / liter', 'Precio / litro');
  String get enchiTanque =>
      _s('Enchi o tanque', 'Filled the tank', 'Llené el tanque');
  String get ignorarNoCalculo => _s(
    'Ignorar no cálculo da média',
    'Ignore in average',
    'Ignorar en el promedio',
  );
  String get ignorarNoCalculoDica => _s(
    'Para um abastecimento esquecido antes dele, que distorce a média. '
        'Os litros e o custo continuam contando.',
    'For a forgotten fill-up before it that skews the average. Liters and '
        'cost still count.',
    'Para un tanqueo olvidado anterior que distorsiona el promedio. Los '
        'litros y el costo siguen contando.',
  );
  String get ignoradoLabel => _s('ignorado', 'ignored', 'ignorado');
  String get postoOpc =>
      _s('Posto (opcional)', 'Station (optional)', 'Estación (opcional)');
  String get postoHint => _s(
    'Ex.: Shell da avenida',
    'e.g. Shell on Main St',
    'Ej.: Shell de la avenida',
  );
  String get observacaoOpc =>
      _s('Observação (opcional)', 'Note (optional)', 'Nota (opcional)');
  String get preenchaUmCampo => _s(
    'Preencha ao menos um campo (odômetro, litros ou preço).',
    'Fill at least one field (odometer, liters or price).',
    'Completa al menos un campo (odómetro, litros o precio).',
  );

  // ───────────────────────────── consumo / média ─────────────────────────────
  String get calcularMedia =>
      _s('Calcular média', 'Calc. mileage', 'Calcular consumo');
  String get mediaGeral =>
      _s('Média geral', 'Overall mileage', 'Consumo medio');
  String get semMediaAinda => _s(
    'Registre pelo menos dois abastecimentos de tanque cheio para ver sua média automática.',
    'Log at least two full-tank fill-ups to see your automatic mileage.',
    'Registra al menos dos cargas de tanque lleno para ver tu consumo automático.',
  );
  String get mediaAvulsa => _s(
    'Média avulsa (cidade × rodovia)',
    'Quick mileage (city × highway)',
    'Consumo puntual (ciudad × ruta)',
  );
  String get usarCalcularMedia => _s(
    'Use "Calcular média" para medir um trecho: informe km e litros e marque se foi cidade ou rodovia.',
    'Use "Calc. mileage" to measure a leg: enter km and liters and mark city or highway.',
    'Usa "Calcular consumo" para medir un tramo: indica km y litros y marca ciudad o ruta.',
  );
  String get foraDaMediaLabel =>
      _s('fora da média', 'off average', 'fuera del promedio');
  String get tirarDaMedia => _s(
    'Tirar da média',
    'Exclude from average',
    'Excluir del promedio',
  );
  String get voltarParaMedia => _s(
    'Voltar para a média',
    'Count in average',
    'Volver al promedio',
  );
  String get kmPercorridos =>
      _s('Km percorridos', 'Km driven', 'Km recorridos');
  String get litrosGastos =>
      _s('Litros gastos', 'Liters used', 'Litros usados');
  String get salvarMedicao =>
      _s('Salvar medição', 'Save measurement', 'Guardar medición');

  // ───────────────────────────── revisões ─────────────────────────────
  String get revisoes => _s('Revisões', 'Service', 'Revisiones');
  String get programar => _s('Programar', 'Planned', 'Programar');
  String get historico => _s('Histórico', 'History', 'Historial');
  String get adicionar => _s('Adicionar', 'Add', 'Agregar');
  String get registrar => _s('Registrar', 'Log', 'Registrar');
  String get novaRevisao => _s('Nova revisão', 'New service', 'Nueva revisión');
  String get revisao => _s('Revisão', 'Service', 'Revisión');
  String get reparo => _s('Reparo', 'Repair', 'Reparación');
  String get nadaProgramado =>
      _s('Nada programado ainda', 'Nothing planned yet', 'Nada programado aún');
  String get nadaProgramadoSub => _s(
    'Toque em Adicionar e escolha o ícone da peça.',
    'Tap Add and pick the part icon.',
    'Toca Agregar y elige el ícono de la pieza.',
  );
  String get semRevisoes => _s(
    'Sem revisões registradas',
    'No service logged',
    'Sin revisiones registradas',
  );
  String get semRevisoesSub => _s(
    'Registre o que já foi trocado. A lupa busca por peça, serviço ou oficina.',
    'Log what was already replaced. The search finds parts, services or shops.',
    'Registra lo que ya se cambió. La lupa busca por pieza, servicio o taller.',
  );
  String get buscarPecaServico => _s(
    'Buscar peça, serviço, oficina…',
    'Search part, service, shop…',
    'Buscar pieza, servicio, taller…',
  );
  String get revisaoPodeVencida => _s(
    'Sua revisão pode estar vencida',
    'Your service may be overdue',
    'Tu revisión puede estar vencida',
  );
  String get proximaRevisao =>
      _s('Próxima revisão', 'Next service', 'Próxima revisión');
  String get registreParaEstimar => _s(
    'Registre revisões e abastecimentos (com o km do painel) para o app estimar a próxima revisão pela sua rodagem.',
    'Log services and fill-ups (with the dashboard km) so the app can estimate the next service from your driving.',
    'Registra revisiones y cargas (con el km del tablero) para que la app estime la próxima revisión según tu conducción.',
  );
  String get alvo => _s('Alvo', 'Target', 'Objetivo');
  String get previsao => _s('Previsão', 'Forecast', 'Previsión');
  String get estavaPrevista =>
      _s('estava prevista', 'was expected', 'estaba prevista');
  String porMes(String v) => _s('$v/mês', '$v/mo', '$v/mes');
  String get editarItem => _s('Editar item', 'Edit item', 'Editar ítem');
  String get aCadaKm => _s('A cada (km)', 'Every (km)', 'Cada (km)');
  String feitoReagendado(String km) => _s(
    'Feito! Reagendado para $km.',
    'Done! Rescheduled to $km.',
    '¡Hecho! Reprogramado para $km.',
  );
  String paraKm(String km) => _s('para $km', 'at $km', 'a $km');
  String get vencido => _s('vencido', 'overdue', 'vencido');
  String faltamKm(String km) => _s('faltam $km', '$km left', 'faltan $km');
  String aCadaKmValor(String km) => _s('a cada $km', 'every $km', 'cada $km');
  String get tituloRevisaoHint => _s(
    'Ex.: Revisão dos 40 mil',
    'e.g. 40k service',
    'Ej.: Revisión de los 40 mil',
  );
  String get titulo => _s('Título', 'Title', 'Título');
  String get oficinaConcessionaria => _s(
    'Oficina / concessionária',
    'Shop / dealership',
    'Taller / concesionario',
  );
  String get oficinaHint => _s(
    'Ex.: Auto Center do João',
    "e.g. Joe's Auto Center",
    'Ej.: Auto Center de Juan',
  );
  String get textoOrcamento =>
      _s('Texto do orçamento', 'Quote text', 'Texto del presupuesto');
  String get lendo => _s('Lendo…', 'Reading…', 'Leyendo…');
  String get coleOrcamento => _s(
    'Cole aqui o texto do orçamento — fica buscável pela lupa.',
    'Paste the quote text here — it becomes searchable.',
    'Pega aquí el texto del presupuesto — queda buscable con la lupa.',
  );
  String get preco => _s('Preço', 'Price', 'Precio');
  String get toquePecaEditar => _s(
    'Toque numa peça para editar ou pôr preço.',
    'Tap a part to edit or add a price.',
    'Toca una pieza para editar o poner precio.',
  );
  String get nomeDaPeca =>
      _s('Peça / serviço', 'Part / service', 'Pieza / servicio');
  String get observacoes => _s('Observações', 'Notes', 'Notas');
  String get observacoesHint => _s(
    'Anotações sobre esta revisão…',
    'Notes about this service…',
    'Notas sobre esta revisión…',
  );
  String get naoLeuImagem => _s(
    'Não foi possível ler a imagem.',
    "Couldn't read the image.",
    'No se pudo leer la imagen.',
  );
  String get nenhumTextoFoto => _s(
    'Nenhum texto reconhecido na foto.',
    'No text recognized in the photo.',
    'No se reconoció texto en la foto.',
  );
  String get tirarFoto => _s(
    'Tirar foto do orçamento',
    'Take a photo of the quote',
    'Tomar foto del presupuesto',
  );
  String get escolherGaleria =>
      _s('Escolher da galeria', 'Pick from gallery', 'Elegir de la galería');
  String get voltar => _s('Voltar', 'Back', 'Volver');
  String get oQueImportar => _s(
    'O que importar do orçamento',
    'What to import from the quote',
    'Qué importar del presupuesto',
  );
  String get oQueImportarSub => _s(
    'Marque as linhas que são peças/serviços. Use a lupa para achar um item específico. O texto completo também fica salvo e buscável.',
    'Check the lines that are parts/services. Use the search to find a specific item. The full text is also saved and searchable.',
    'Marca las líneas que son piezas/servicios. Usa la lupa para hallar un ítem. El texto completo también queda guardado y buscable.',
  );
  String get buscarItemOrcamento => _s(
    'Buscar item do orçamento…',
    'Search quote item…',
    'Buscar ítem del presupuesto…',
  );
  String get nenhumItemEncontrado => _s(
    'Nenhum item encontrado.',
    'No item found.',
    'Ningún ítem encontrado.',
  );
  String get marcarTodos => _s('Marcar todos', 'Select all', 'Marcar todos');
  String get desmarcarTodos =>
      _s('Desmarcar todos', 'Deselect all', 'Desmarcar todos');
  String importarN(int n) =>
      _s('Importar ($n)', 'Import ($n)', 'Importar ($n)');

  // ───────────────────────────── calibragem ─────────────────────────────
  String get calibragem => _s('Calibragem', 'Tire pressure', 'Presión');
  String get calibragemRecomendada => _s(
    'Calibragem recomendada',
    'Recommended pressure',
    'Presión recomendada',
  );
  String get definir => _s('Definir', 'Set', 'Definir');
  String get editar => _s('Editar', 'Edit', 'Editar');
  String get toqueDefinir => _s(
    'Toque em "Definir" e ajuste com − / +.',
    'Tap "Set" and adjust with − / +.',
    'Toca "Definir" y ajusta con − / +.',
  );
  String get cadastreCarroCalibragem => _s(
    'Cadastre o carro (tela inicial) para definir a calibragem recomendada aqui.',
    'Add the car (home screen) to set the recommended pressure here.',
    'Registra el auto (pantalla inicial) para definir la presión recomendada aquí.',
  );
  String get dianteiro => _s('Dianteiro', 'Front', 'Delantero');
  String get traseiro => _s('Traseiro', 'Rear', 'Trasero');
  String get ultimaCalibragem =>
      _s('Última calibragem', 'Last check', 'Última calibración');
  String get aindaNaoRegistrada =>
      _s('Ainda não registrada', 'Not logged yet', 'Aún no registrada');
  String get valeCalibrar => _s(
    'Já faz um tempo — vale calibrar.',
    "It's been a while — worth checking.",
    'Ya pasó un tiempo — conviene revisar.',
  );
  String get registrarCalibragem =>
      _s('Registrar calibragem', 'Log tire check', 'Registrar calibración');
  String get observacaoOpcional =>
      _s('Observação (opcional)', 'Note (optional)', 'Nota (opcional)');

  // ───────────────────────────── minha FIPE ─────────────────────────────
  String get minhaFipe =>
      _s('Minha FIPE', 'My value (FIPE)', 'Mi valor (FIPE)');
  String get consultarFipe =>
      _s('Consultar tabela FIPE', 'Look up FIPE table', 'Consultar tabla FIPE');
  String get consultarFipeSub => _s(
    'Selecione marca, modelo e ano — dá para cadastrar o carro por aqui.',
    'Pick make, model and year — you can register the car from here.',
    'Elige marca, modelo y año — puedes registrar el auto desde aquí.',
  );
  String get usarComoMeuCarro =>
      _s('Usar como meu carro', 'Use as my car', 'Usar como mi auto');
  String get informarValorManual => _s(
    'Informar valor manualmente',
    'Enter value manually',
    'Indicar valor manualmente',
  );
  String get atualizarFipe =>
      _s('Atualizar FIPE', 'Update FIPE', 'Actualizar FIPE');
  String fipeAtualizada(String valor) => _s(
    'FIPE atualizada: $valor',
    'FIPE updated: $valor',
    'FIPE actualizada: $valor',
  );
  String get fipeSemCodigo => _s(
    'Este carro ainda não tem o código da FIPE. Consulte a tabela na parte de cima para poder atualizar.',
    "This car has no FIPE code yet. Look it up above to enable updates.",
    'Este auto aún no tiene el código FIPE. Consúltalo arriba para poder actualizar.',
  );
  String get valorRs => _s('Valor (R\$)', 'Value', 'Valor');
  String get valorHint => _s('Ex.: 45000', 'e.g. 45000', 'Ej.: 45000');
  String get valorAtualVeiculo => _s(
    'Valor atual do veículo',
    'Current car value',
    'Valor actual del auto',
  );
  String get informadoManualmente =>
      _s('informado manualmente', 'entered manually', 'indicado manualmente');
  String refPrefixo(String mes) => _s('Ref.: $mes', 'Ref.: $mes', 'Ref.: $mes');
  String emData(String d) => _s('em $d', 'on $d', 'el $d');
  String get carroCadastradoFipe => _s(
    'Carro cadastrado pela FIPE. Adicione a placa no cartão do veículo.',
    'Car added from FIPE. Add the plate on the car card.',
    'Auto registrado por FIPE. Agrega la matrícula en la tarjeta del auto.',
  );
  String get veiculoAtualizadoFipe => _s(
    'Veículo atualizado pela FIPE.',
    'Car updated from FIPE.',
    'Auto actualizado por FIPE.',
  );
  String get marca => _s('Marca', 'Make', 'Marca');
  String get modelo => _s('Modelo', 'Model', 'Modelo');
  String get ano => _s('Ano', 'Year', 'Año');
  String get toqueParaBuscar =>
      _s('Toque para buscar', 'Tap to search', 'Toca para buscar');
  String buscarX(String campo) => _s(
    'Buscar ${campo.toLowerCase()}…',
    'Search ${campo.toLowerCase()}…',
    'Buscar ${campo.toLowerCase()}…',
  );
  String get fipeIndisponivel => _s(
    'Não foi possível consultar a FIPE agora. Verifique a internet.',
    "Couldn't reach FIPE right now. Check your connection.",
    'No se pudo consultar FIPE ahora. Verifica la conexión.',
  );
  String get falhaModelos => _s(
    'Falha ao carregar modelos.',
    'Failed to load models.',
    'Error al cargar modelos.',
  );
  String get falhaAnos => _s(
    'Falha ao carregar anos.',
    'Failed to load years.',
    'Error al cargar años.',
  );
  String get falhaValor => _s(
    'Falha ao consultar o valor.',
    'Failed to look up the value.',
    'Error al consultar el valor.',
  );
  String get buscarNaFipe => _s(
    'Buscar na tabela FIPE',
    'Search FIPE table',
    'Buscar en la tabla FIPE',
  );
  String get selecioneMarcaModeloAno => _s(
    'Selecione marca, modelo e ano do seu carro.',
    'Pick your car make, model and year.',
    'Elige la marca, modelo y año de tu auto.',
  );
  String get usarEstesDados =>
      _s('Usar estes dados', 'Use these', 'Usar estos datos');

  // ───────────────────────────── lembretes ─────────────────────────────
  String get lembretes => _s('Lembretes', 'Reminders', 'Recordatorios');
  String get novo => _s('Novo', 'New', 'Nuevo');
  String get semLembretes =>
      _s('Sem lembretes', 'No reminders', 'Sin recordatorios');
  String get semLembretesSub => _s(
    'Cadastre vencimentos de IPVA, seguro, licenciamento e afins. O app mostra quantos dias faltam.',
    'Add due dates for taxes, insurance, registration and the like. The app shows how many days are left.',
    'Registra vencimientos de impuestos, seguro, patente y demás. La app muestra cuántos días faltan.',
  );
  String get pago => _s('Pago', 'Paid', 'Pagado');
  String get pagoProximoPeriodo => _s(
    'Pago — próximo período',
    'Paid — next period',
    'Pagado — próximo período',
  );
  String get marcarPago => _s('Marcar pago', 'Mark paid', 'Marcar pagado');
  String get novoLembrete =>
      _s('Novo lembrete', 'New reminder', 'Nuevo recordatorio');
  String get lembrete => _s('Lembrete', 'Reminder', 'Recordatorio');
  String get tituloOpc =>
      _s('Título (opcional)', 'Title (optional)', 'Título (opcional)');
  String get tituloLembreteHint => _s(
    'Ex.: IPVA 2026 — cota única',
    'e.g. Insurance 2026 — single payment',
    'Ej.: Seguro 2026 — pago único',
  );
  String venceEm(String d) => _s('Vence em $d', 'Due on $d', 'Vence el $d');
  String get horario => _s('Horário', 'Time', 'Hora');
  String horarioEm(String h) =>
      _s('Avisar às $h', 'Notify at $h', 'Avisar a las $h');
  String get valorRsOpc =>
      _s('Valor (R\$, opcional)', 'Amount (optional)', 'Importe (opcional)');
  String get repeticao => _s('Repetição', 'Repeat', 'Repetición');

  // ───────────────────────────── veículo ─────────────────────────────
  String get cadastrarCarro =>
      _s('Cadastrar carro', 'Add car', 'Registrar auto');
  String get meuCarro => _s('Meu carro', 'My car', 'Mi auto');
  String get excluirCarro => _s('Excluir carro', 'Delete car', 'Eliminar auto');
  String get excluirEsteCarro =>
      _s('Excluir este carro?', 'Delete this car?', '¿Eliminar este auto?');
  String get excluirCarroSub => _s(
    'O carro sai da lista. Os lançamentos dele deixam de aparecer.',
    'The car leaves the list. Its records stop showing.',
    'El auto sale de la lista. Sus registros dejan de aparecer.',
  );
  String get busqueSeuCarroFipe => _s(
    'Busque seu carro na tabela FIPE (marca, modelo, ano).',
    'Look up your car in the FIPE table (make, model, year).',
    'Busca tu auto en la tabla FIPE (marca, modelo, año).',
  );
  String get pesquisarCarro =>
      _s('Pesquisar carro', 'Search car', 'Buscar auto');
  String get apelidoOpc =>
      _s('Apelido (opcional)', 'Nickname (optional)', 'Apodo (opcional)');
  String get apelidoHint =>
      _s('Ex.: Meu Onix', 'e.g. My Civic', 'Ej.: Mi auto');
  String get placaOpc =>
      _s('Placa (opcional)', 'Plate (optional)', 'Matrícula (opcional)');
  String get tanqueOpc => _s(
    'Tanque (litros, opcional)',
    'Tank (liters, optional)',
    'Tanque (litros, opcional)',
  );
  String get intervaloRevisao =>
      _s('Intervalo de revisão', 'Service interval', 'Intervalo de revisión');
  String get ouMeses => _s('ou (meses)', 'or (months)', 'o (meses)');

  // ───────────────────────────── datas / relativo ─────────────────────────────
  String get hoje => _s('hoje', 'today', 'hoy');
  String get amanha => _s('amanhã', 'tomorrow', 'mañana');
  String get ontem => _s('ontem', 'yesterday', 'ayer');
  String emDias(int d) => _s('em $d dias', 'in $d days', 'en $d días');
  String haDias(int d) => _s('há $d dias', '$d days ago', 'hace $d días');

  /// "hoje", "amanhã", "em 12 dias", "há 3 dias" — no idioma atual.
  String desdeAte(DateTime alvo, {DateTime? agora}) {
    final base = agora ?? DateTime.now();
    final dias = DateTime(
      alvo.year,
      alvo.month,
      alvo.day,
    ).difference(DateTime(base.year, base.month, base.day)).inDays;
    if (dias == 0) return hoje;
    if (dias == 1) return amanha;
    if (dias == -1) return ontem;
    if (dias > 1) return emDias(dias);
    return haDias(-dias);
  }

  // ───────────────────────────── notificações ─────────────────────────────
  String notifVenceHoje(String nome) =>
      _s('$nome vence hoje.', '$nome is due today.', '$nome vence hoy.');
  String notifVence3Dias(String nome) => _s(
    '$nome vence em 3 dias.',
    '$nome is due in 3 days.',
    '$nome vence en 3 días.',
  );
  String notifRevisaoChegando(String km) => _s(
    'Sua próxima revisão está chegando (~$km).',
    'Your next service is coming up (~$km).',
    'Tu próxima revisión se acerca (~$km).',
  );

  // ───────────────────────── rótulos de enums ─────────────────────────
  String rotuloCombustivel(Combustivel c) => switch (c) {
    Combustivel.flex => _s('Flex', 'Flex', 'Flex'),
    Combustivel.gasolina => _s('Gasolina', 'Gasoline', 'Gasolina'),
    Combustivel.etanol => _s('Etanol', 'Ethanol', 'Etanol'),
    Combustivel.diesel => _s('Diesel', 'Diesel', 'Diésel'),
    Combustivel.gnv => _s('GNV', 'CNG', 'GNC'),
  };

  String rotuloTipoTrecho(TipoTrecho t) => switch (t) {
    TipoTrecho.cidade => _s('Cidade', 'City', 'Ciudad'),
    TipoTrecho.rodovia => _s('Rodovia', 'Highway', 'Ruta'),
    TipoTrecho.misto => _s('Misto', 'Mixed', 'Mixto'),
  };

  String rotuloTipoLembrete(TipoLembrete t) => switch (t) {
    TipoLembrete.ipva => _s('IPVA', 'Tax', 'Impuesto'),
    TipoLembrete.seguro => _s('Seguro', 'Insurance', 'Seguro'),
    TipoLembrete.licenciamento => _s(
      'Licenciamento',
      'Registration',
      'Patente',
    ),
    TipoLembrete.multa => _s('Multa', 'Fine', 'Multa'),
    TipoLembrete.revisao => _s('Revisão', 'Service', 'Revisión'),
    TipoLembrete.pedagio => _s('Pedágio', 'Toll', 'Peaje'),
    TipoLembrete.estacionamento => _s(
      'Estacionamento',
      'Parking',
      'Estacionamiento',
    ),
    TipoLembrete.outro => _s('Outro', 'Other', 'Otro'),
  };

  String rotuloRecorrencia(Recorrencia r) => switch (r) {
    Recorrencia.nenhuma => _s('Sem repetição', 'No repeat', 'Sin repetición'),
    Recorrencia.mensal => _s('Mensal', 'Monthly', 'Mensual'),
    Recorrencia.anual => _s('Anual', 'Yearly', 'Anual'),
  };

  // ───────────────────────── layout novo (v0.54) ─────────────────────────
  String get outro => _s('Outro', 'Other', 'Otro');
  String get combustivelTitulo => _s('Combustível', 'Fuel', 'Combustible');
  String get consumo => _s('Consumo', 'Mileage', 'Consumo');
  String get gasto => _s('Gasto', 'Spent', 'Gasto');
  String get nesteMes => _s('neste mês', 'this month', 'este mes');
  String kmNesteMes(String km) => _s('$km neste mês', '$km this month', '$km este mes');
  String get semKm => _s('Quilometragem ainda não registrada',
      'Odometer not logged yet', 'Kilometraje aún no registrado');
  String get mediaGeralCurta => _s('média geral', 'overall', 'promedio');
  String get fipe => _s('FIPE', 'Value', 'FIPE');
  String get nenhum => _s('Nenhum', 'None', 'Ninguno');
  String get nuncaRegistrada => _s('sem registro', 'not logged', 'sin registro');
  String get valeCalibrarCurto => _s('vale calibrar', 'worth checking', 'conviene revisar');
  String nVencidos(int n) => n == 1
      ? _s('1 vencido', '1 overdue', '1 vencido')
      : _s('$n vencidos', '$n overdue', '$n vencidos');
  String get revisaoVencidaCurta => _s('Vencida', 'Overdue', 'Vencida');
  String get custoCarro => _s('Custo do carro', 'Car cost', 'Costo del auto');
  String get seusCarros => _s('Seus carros', 'Your cars', 'Tus autos');
  // Atenção
  String venceu(String nome) => _s('$nome venceu', '$nome is overdue', '$nome venció');
  String get jaPaguei => _s('Já paguei', 'Paid', 'Ya pagué');
  String get feito => _s('Feito', 'Done', 'Hecho');
  String get mudarData => _s('Mudar a data', 'Change date', 'Cambiar fecha');
  String get calibrarPneus => _s('Calibrar os pneus', 'Check tire pressure', 'Calibrar neumáticos');
  String ultimaFoi(String quando) => _s('a última foi $quando', 'last was $quando', 'la última fue $quando');
  String get calibreiHoje => _s('Calibrei hoje', 'Done today', 'Calibré hoy');
  String get lembrar7Dias => _s('Lembrar em 7 dias', 'Remind in 7 days', 'Recordar en 7 días');
  String get registrarRevisao => _s('Registrar', 'Log it', 'Registrar');
  String get verRevisoes => _s('Ver revisões', 'See services', 'Ver revisiones');
  String maisLembretes(int n) => _s('Ver mais $n', 'See $n more', 'Ver $n más');
  // Revisões com ícones (Programar e Histórico)
  /// Nome curto de um botão da grade; [nome] é o texto salvo (sempre em pt).
  String nomeAtalho(String nome) => switch (nome) {
        'Óleo do motor' => _s('Óleo', 'Oil', 'Aceite'),
        'Filtro de óleo' => _s('Filtro óleo', 'Oil filter', 'Filtro aceite'),
        'Filtro de ar' => _s('Filtro ar', 'Air filter', 'Filtro aire'),
        'Pastilhas de freio' => _s('Freio', 'Brakes', 'Frenos'),
        'Pneus' => _s('Pneus', 'Tires', 'Neumáticos'),
        'Alinhamento e balanceamento' => _s('Alinhar', 'Alignment', 'Alinear'),
        'Bateria' => _s('Bateria', 'Battery', 'Batería'),
        'Velas de ignição' => _s('Velas', 'Spark plugs', 'Bujías'),
        'Correia dentada' => _s('Correia', 'Timing belt', 'Correa'),
        'Aditivo do radiador (arrefecimento)' => _s('Radiador', 'Coolant', 'Radiador'),
        'Palhetas do limpador' => _s('Palhetas', 'Wipers', 'Plumillas'),
        _ => nome,
      };
  String nomeArea(Area a) => switch (a) {
        Area.oleo => _s('Óleo', 'Oil', 'Aceite'),
        Area.filtro => _s('Filtros', 'Filters', 'Filtros'),
        Area.freio => _s('Freio', 'Brakes', 'Frenos'),
        Area.pneu => _s('Pneus', 'Tires', 'Neumáticos'),
        Area.alinhamento => _s('Alinhar', 'Alignment', 'Alinear'),
        Area.bateria => _s('Bateria', 'Battery', 'Batería'),
        Area.vela => _s('Velas', 'Spark plugs', 'Bujías'),
        Area.correia => _s('Correia', 'Belts', 'Correa'),
        Area.radiador => _s('Radiador', 'Coolant', 'Radiador'),
        Area.palheta => _s('Palhetas', 'Wipers', 'Plumillas'),
        Area.luz => _s('Luzes', 'Lights', 'Luces'),
        Area.suspensao => _s('Suspensão', 'Suspension', 'Suspensión'),
        Area.cambio => _s('Câmbio', 'Gearbox', 'Caja'),
        Area.ar => _s('Ar', 'A/C', 'Aire'),
        Area.outro => _s('Outros', 'Other', 'Otros'),
      };
  String get oQueFoiFeito => _s('O que foi feito?', 'What was done?', '¿Qué se hizo?');
  String get oQueProgramar => _s('O que programar?', 'What to plan?', '¿Qué programar?');
  String get outroItem => _s('Outro', 'Other', 'Otro');
  String get buscarOuEscrever => _s('Busque ou escreva', 'Search or type', 'Busca o escribe');
  String usarTexto(String s) => _s('Usar "$s"', 'Use "$s"', 'Usar "$s"');
  String get fotografarNota => _s('Fotografar a nota', 'Scan the invoice', 'Fotografiar la factura');
  String get preencheSozinho => _s('Peças, valor, km e data', 'Parts, price, km and date', 'Piezas, valor, km y fecha');
  String get contaProxima => _s('Conta para a próxima revisão', 'Counts toward the next service', 'Cuenta para la próxima revisión');
  String get soHistorico => _s('Fica só no histórico', 'Stays in history only', 'Queda solo en el historial');
  String get repetirUltima => _s('Igual à última', 'Same as last', 'Igual a la última');
  String somarPecas(String v) => _s('Somar peças: $v', 'Sum parts: $v', 'Sumar piezas: $v');
  String get quando => _s('Quando?', 'When?', '¿Cuándo?');
  String get onde => _s('Onde?', 'Where?', '¿Dónde?');
  String get outraOficina => _s('Outra', 'Other', 'Otro');
  String get outraData => _s('Outro dia', 'Other day', 'Otro día');
  String get escolhaUmaPeca => _s('Escolha o que foi feito.', 'Pick what was done.', 'Elige qué se hizo.');
  String daquiA(String km) => _s('+ $km', '+ $km', '+ $km');
  String get avisar => _s('Me avisar', 'Remind me', 'Avisarme');
  String get repetir => _s('Repetir', 'Repeat', 'Repetir');
  String get semKmAlvo => _s('Sem km', 'No km', 'Sin km');
  String passouKm(String km) => _s('passou $km', '$km over', 'pasó $km');
  String get porNoHistorico => _s('Pôr no histórico', 'Add to history', 'Al historial');
  String repetirAos(String km) => _s('De novo aos $km', 'Again at $km', 'De nuevo a los $km');
  String programadoAos(String km) => _s('Programado para $km.', 'Planned for $km.', 'Programado para $km.');
  String ultimaVez(String quando) => _s('Última vez: $quando', 'Last time: $quando', 'Última vez: $quando');
  String rodouDepois(String km) => _s('$km rodados depois', '$km driven since', '$km recorridos desde');
  // Desfazer
  String get desfazer => _s('Desfazer', 'Undo', 'Deshacer');
  String get apagado => _s('Apagado.', 'Deleted.', 'Eliminado.');
  String nApagados(int n) => _s('$n apagados.', '$n deleted.', '$n eliminados.');
  String get marcadoFeito => _s('Marcado como resolvido.', 'Marked as done.', 'Marcado como resuelto.');
  String get calibragemRegistrada => _s('Calibragem registrada.', 'Tire check logged.', 'Calibración registrada.');
  String get avisoAdiado => _s('Aviso adiado por 7 dias.', 'Snoozed for 7 days.', 'Aviso pospuesto 7 días.');
  // Abastecer
  String get quilometragem => _s('Quilometragem', 'Odometer', 'Kilometraje');
  String get litrosCampo => _s('Litros', 'Liters', 'Litros');
  String get valorPago => _s('Valor pago', 'Amount paid', 'Valor pagado');
  String get precoDoLitro => _s('Preço do litro', 'Price per liter', 'Precio del litro');
  String kmDesdeUltimo(String km) => _s('$km desde o último', '$km since last', '$km desde el último');
  String kmMenor(String km) => _s('menor que o último, $km', 'lower than last, $km', 'menor que el último, $km');
  String usarSugestao(String km) => _s('Usar $km', 'Use $km', 'Usar $km');
  String porLitro(String v) => _s('dá $v por litro', '$v per liter', '$v por litro');
  String totalDe(String v) => _s('total de $v', 'total $v', 'total de $v');
  String get posto => _s('Posto', 'Station', 'Estación');
  String get maisOpcoes => _s('Mais opções', 'More options', 'Más opciones');
  String get informarPreco => _s('Digitar o preço do litro', 'Enter price per liter', 'Ingresar precio del litro');
  String get informarPrecoSub => _s('No lugar do valor pago', 'Instead of the amount paid', 'En lugar del valor pagado');
  String get pronto => _s('Pronto', 'Done', 'Listo');
  String get porLitroUnidade => _s('por litro', 'per liter', 'por litro');
  String get hojeCap => _s('Hoje', 'Today', 'Hoy');
  String get ontemCap => _s('Ontem', 'Yesterday', 'Ayer');
  // Combustível
  String emMes(String mes) => _s('em $mes', 'in $mes', 'en $mes');
  String melhorQueMedia(String m) => _s('melhor que a média geral, $m', 'better than overall, $m', 'mejor que el promedio, $m');
  String piorQueMedia(String m) => _s('abaixo da média geral, $m', 'below overall, $m', 'por debajo del promedio, $m');
  String naMedia(String m) => _s('igual à média geral, $m', 'same as overall, $m', 'igual al promedio, $m');
  String melhorPior(String a, String b) => _s('Melhor trecho $a, pior $b', 'Best leg $a, worst $b', 'Mejor tramo $a, peor $b');
  String emLitros(String v, String l) => _s('$v em $l', '$v for $l', '$v en $l');
  String get semDadoNoMes => _s('sem dado neste mês', 'no data this month', 'sin datos este mes');
  String dia(int d) => _s('Dia $d', 'Day $d', 'Día $d');
  String trechoDe(String km, String l) => _s('$km com $l', '$km with $l', '$km con $l');
  String get foraDaMediaDica => _s('Use quando a quilometragem foi anotada errada.',
      'Use it when the odometer was logged wrong.', 'Úsalo cuando el kilometraje se anotó mal.');
  // Custo
  String get porMesAba => _s('Mês', 'Month', 'Mes');
  String get porAnoAba => _s('Ano', 'Year', 'Año');
  String get desdeInicio => _s('Tudo', 'All', 'Todo');
  String porKm(String v) => _s('$v por km rodado', '$v per km driven', '$v por km recorrido');
  String get semKmPeriodo => _s('Sem quilometragem suficiente para calcular por km',
      'Not enough odometer data for cost per km', 'Sin kilometraje suficiente para calcular por km');
  String get revisoesReparos => _s('Revisões e reparos', 'Service and repairs', 'Revisiones y reparaciones');
  String get custoVazio => _s('Nenhum gasto lançado neste período.', 'No costs logged in this period.', 'Sin gastos en este período.');
  String kmRodados(String km) => _s('$km rodados', '$km driven', '$km recorridos');

  String get emDiaTitulo => _s('Em dia', 'Up to date', 'Al día');
  String paraODia(String d) => _s('para $d', 'for $d', 'para el $d');

  /// Título do lembrete, ou o tipo dele quando não tem título.
  String nomeLembrete(Lembrete l) => l.titulo.trim().isNotEmpty ? l.titulo.trim() : rotuloTipoLembrete(l.tipo);

  /// Tipos que se resolvem pagando ("Já paguei"); os outros, "Feito".
  bool ehConta(TipoLembrete t) => t != TipoLembrete.revisao && t != TipoLembrete.outro;
  String get faltamLitros => _s('Digite também os litros (ou o preço do litro, em Mais opções).',
      'Enter the liters too (or the price per liter, in More options).',
      'Ingresa también los litros (o el precio del litro, en Más opciones).');
  String desde(String quando) => _s('Desde $quando', 'Since $quando', 'Desde $quando');
  String get anterior => _s('Anterior', 'Previous', 'Anterior');
  String get seguinte => _s('Seguinte', 'Next', 'Siguiente');
}
