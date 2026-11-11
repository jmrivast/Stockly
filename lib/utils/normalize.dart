/// Normaliza búsquedas para ignorar mayúsculas, espacios y tildes.
String normalize(String value) {
  var result = value.toLowerCase().trim();
  const chars = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  chars.forEach((from, to) => result = result.replaceAll(from, to));
  return result;
}
