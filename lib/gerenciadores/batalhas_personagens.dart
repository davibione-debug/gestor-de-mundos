import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/npc.dart';
import 'batalhas.dart' show StatusBatalha;

class BatalhaPersonagem {
  final int id;
  final NPC personagem;

  int pv;
  final Map<String, int> conhecimentos;
  final Map<String, int> conhecimentosMaximos;
  List<StatusBatalha> status;
  bool minimizada;

  BatalhaPersonagem({
    required this.id,
    required this.personagem,
    required this.pv,
    required this.conhecimentos,
    required this.conhecimentosMaximos,
    required this.status,
    this.minimizada = false,
  });
}

final batalhasPersonagensProvider =
    StateNotifierProvider<BatalhasPersonagensNotifier, List<BatalhaPersonagem>>(
  (ref) => BatalhasPersonagensNotifier(),
);

class BatalhasPersonagensNotifier
    extends StateNotifier<List<BatalhaPersonagem>> {
  BatalhasPersonagensNotifier() : super([]);

  int _proximoId = 1;

  BatalhaPersonagem? porId(int id) {
    for (final batalha in state) {
      if (batalha.id == id) return batalha;
    }
    return null;
  }

  int abrir(NPC personagem) {
    final valores = <String, int>{
      'Captura': personagem.captura,
      'Controle': personagem.controle,
      'Compreensão': personagem.compreensao,
      'Tratamento': personagem.tratamento,
      'Ecologia': personagem.ecologia,
    };

    final batalha = BatalhaPersonagem(
      id: _proximoId++,
      personagem: personagem,
      pv: personagem.pv,
      conhecimentos: Map<String, int>.from(valores),
      conhecimentosMaximos: Map<String, int>.from(valores),
      status: [],
    );

    for (final outra in state) {
      outra.minimizada = true;
    }

    state = [...state, batalha];
    return batalha.id;
  }

  void ativar(int id) {
    final batalha = porId(id);
    if (batalha == null) return;

    for (final outra in state) {
      outra.minimizada = outra.id != id;
    }
    batalha.minimizada = false;
    state = [...state];
  }

  void minimizar(int id) {
    final batalha = porId(id);
    if (batalha == null) return;
    batalha.minimizada = true;
    state = [...state];
  }

  void fechar(int id) {
    state = state.where((batalha) => batalha.id != id).toList();
  }

  void alterarPv(int id, int valor) {
    final batalha = porId(id);
    if (batalha == null) return;
    batalha.pv = (batalha.pv + valor).clamp(0, batalha.personagem.pv);
    state = [...state];
  }

  void alterarConhecimento(int id, String nome, int valor) {
    final batalha = porId(id);
    if (batalha == null ||
        !batalha.conhecimentos.containsKey(nome) ||
        !batalha.conhecimentosMaximos.containsKey(nome)) {
      return;
    }

    final atual = batalha.conhecimentos[nome] ?? 0;
    final maximo = batalha.conhecimentosMaximos[nome] ?? 0;
    batalha.conhecimentos[nome] = (atual + valor).clamp(0, maximo);
    state = [...state];
  }

  void adicionarStatus(int id, StatusBatalha status) {
    final batalha = porId(id);
    if (batalha == null) return;
    batalha.status.add(status);
    state = [...state];
  }

  void alterarStatusDuracao(int id, int indice, int valor) {
    final batalha = porId(id);
    if (batalha == null || indice < 0 || indice >= batalha.status.length) {
      return;
    }
    batalha.status[indice].duracao =
        (batalha.status[indice].duracao + valor).clamp(1, 999);
    state = [...state];
  }

  void fimTurno(int id) {
    final batalha = porId(id);
    if (batalha == null) return;

    for (final status in batalha.status) {
      status.duracao--;
    }
    batalha.status.removeWhere((status) => status.duracao <= 0);
    state = [...state];
  }
}
