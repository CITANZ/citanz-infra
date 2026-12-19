function handler(event) {
  var request = event.request;
  var host = request.headers.host && request.headers.host.value.toLowerCase();
  if (host !== 'cita.org.nz' && host !== 'cita.org.nz:443' && host !== 'cita.org.nz:80') {
    return request;
  }

  var parts = [];
  var query = request.querystring || {};
  Object.keys(query).forEach(function (key) {
    var values = query[key].multiValue || [query[key]];
    values.forEach(function (item) {
      // CloudFront passes the original percent-encoded query components.
      parts.push(key + '=' + item.value);
    });
  });
  var location = 'https://www.cita.org.nz' + request.uri;
  if (parts.length) location += '?' + parts.join('&');

  return {
    statusCode: 301,
    statusDescription: 'Moved Permanently',
    headers: { location: { value: location } }
  };
}
