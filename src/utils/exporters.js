const csvEscape = (value) => {
  const text = value == null ? '' : String(value);
  return `"${text.replace(/"/g, '""')}"`;
};

const attendanceToCsv = (rows) => {
  const headers = ['Employee', 'Email', 'Punch In', 'Punch Out', 'Hours', 'Location', 'Status'];
  const lines = rows.map((row) => [
    `${row.first_name} ${row.last_name}`,
    row.email,
    row.punch_in_time,
    row.punch_out_time || '',
    row.working_hours || 0,
    row.location || '',
    row.status
  ].map(csvEscape).join(','));
  return [headers.join(','), ...lines].join('\n');
};

const escapePdfText = (text) => String(text ?? '').replace(/\\/g, '\\\\').replace(/\(/g, '\\(').replace(/\)/g, '\\)');

const attendanceToPdf = (rows) => {
  const lines = [
    'KIPLPunch Attendance Report',
    `Generated: ${new Date().toISOString()}`,
    '',
    ...rows.slice(0, 40).map((row) => `${row.first_name} ${row.last_name} | ${row.email} | ${row.status} | ${row.working_hours || 0}h`)
  ];
  const text = lines.map((line, index) => `BT /F1 10 Tf 50 ${780 - index * 16} Td (${escapePdfText(line)}) Tj ET`).join('\n');
  const stream = Buffer.from(text, 'utf8');
  const objects = [
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj',
    '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj',
    '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >> endobj',
    '4 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj',
    `5 0 obj << /Length ${stream.length} >> stream\n${text}\nendstream endobj`
  ];
  let pdf = '%PDF-1.4\n';
  const offsets = [0];
  objects.forEach((object) => {
    offsets.push(Buffer.byteLength(pdf, 'utf8'));
    pdf += `${object}\n`;
  });
  const xrefOffset = Buffer.byteLength(pdf, 'utf8');
  pdf += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  offsets.slice(1).forEach((offset) => {
    pdf += `${String(offset).padStart(10, '0')} 00000 n \n`;
  });
  pdf += `trailer << /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xrefOffset}\n%%EOF`;
  return Buffer.from(pdf, 'utf8');
};

module.exports = { attendanceToCsv, attendanceToPdf };
