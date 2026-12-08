/// Só os dígitos de [valor].
String somenteDigitos(String valor) => valor.replaceAll(RegExp(r'\D'), '');

/// Valida os 11 dígitos e os dois dígitos verificadores do CPF.
bool cpfValido(String valor) {
  final cpf = somenteDigitos(valor);

  if (cpf.length != 11) return false;

  // 000.000.000-00, 111.111.111-11 etc. passam na conta, mas não são válidos.
  if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) return false;

  final digitos = cpf.split('').map(int.parse).toList();

  int digitoVerificador(int quantidade) {
    var soma = 0;
    for (var i = 0; i < quantidade; i++) {
      soma += digitos[i] * (quantidade + 1 - i);
    }
    final resto = (soma * 10) % 11;
    return resto == 10 ? 0 : resto;
  }

  return digitoVerificador(9) == digitos[9] &&
      digitoVerificador(10) == digitos[10];
}
