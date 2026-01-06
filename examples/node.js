/**
 * Exemplo de uso assíncrono do CLI criptopay em Node.js
 *
 * Este módulo fornece funções para criptografia 3DES e geração de RMAC
 * chamando o binário criptopay de forma assíncrona.
 */

import { spawn } from 'node:child_process';

/**
 * Criptografa um número de cartão usando 3DES
 * @param {string} cardNumber - Número do cartão
 * @param {string} key - Chave 3DES (opcional, usa CRIPTOPAY_KEY_3DES se não fornecida)
 * @returns {Promise<string>} Número do cartão criptografado em hexadecimal
 */
export function encrypt3DES(cardNumber, key = null) {
  return new Promise((resolve, reject) => {
    const env = key ? { ...process.env, CRIPTOPAY_KEY_3DES: key } : process.env;
    const child = spawn('criptopay', ['-op', '3des', cardNumber], { env });

    let stdout = '';
    let stderr = '';

    child.stdout.on('data', (data) => {
      stdout += data.toString();
    });

    child.stderr.on('data', (data) => {
      stderr += data.toString();
    });

    child.on('close', (code) => {
      if (code !== 0) {
        reject(new Error(`criptopay exited with code ${code}: ${stderr}`));
      } else {
        resolve(stdout.trim());
      }
    });

    child.on('error', (err) => {
      reject(new Error(`Failed to execute criptopay: ${err.message}`));
    });
  });
}

/**
 * Gera assinatura RMAC para um payload
 * @param {string} payload - Payload em base64
 * @param {string} key - Chave RMAC (opcional, usa CRIPTOPAY_KEY_RMAC se não fornecida)
 * @returns {Promise<string>} Assinatura RMAC em hexadecimal
 */
export function generateRMAC(payload, key = null) {
  return new Promise((resolve, reject) => {
    const env = key ? { ...process.env, CRIPTOPAY_KEY_RMAC: key } : process.env;
    const child = spawn('criptopay', ['-op', 'rmac', payload], { env });

    let stdout = '';
    let stderr = '';

    child.stdout.on('data', (data) => {
      stdout += data.toString();
    });

    child.stderr.on('data', (data) => {
      stderr += data.toString();
    });

    child.on('close', (code) => {
      if (code !== 0) {
        reject(new Error(`criptopay exited with code ${code}: ${stderr}`));
      } else {
        resolve(stdout.trim());
      }
    });

    child.on('error', (err) => {
      reject(new Error(`Failed to execute criptopay: ${err.message}`));
    });
  });
}

/**
 * Processa múltiplas operações em paralelo
 * @param {Array} operations - Array de objetos {type: '3des'|'rmac', input: string, key?: string}
 * @returns {Promise<Array>} Array de resultados
 */
export async function batchProcess(operations) {
  return Promise.all(
    operations.map(op =>
      op.type === '3des'
        ? encrypt3DES(op.input, op.key)
        : generateRMAC(op.input, op.key)
    )
  );
}

// Exemplo de uso
if (import.meta.url === `file://${process.argv[1]}`) {
  try {
    // Configurar chaves via variáveis de ambiente
    process.env.CRIPTOPAY_KEY_3DES = 'F180E06B7A89A88F4A2A52C8EC1C5D1C';
    process.env.CRIPTOPAY_KEY_RMAC = '269289DA6EAD0B20928C8F2F2F6BC752';

    console.log('=== Exemplo 1: Criptografia 3DES ===');
    const encrypted1 = await encrypt3DES('4761120000000148');
    console.log('Cartão criptografado:', encrypted1);
    // Esperado: 53DB70D0CF9A6A1CFAD1298E975ADC1E

    console.log('\n=== Exemplo 2: Criptografia 3DES com chave inline ===');
    const encrypted2 = await encrypt3DES('5067230000009011', 'F180E06B7A89A88F4A2A52C8EC1C5D1C');
    console.log('Cartão criptografado:', encrypted2);
    // Esperado: 3728AD7EAEE5600A5D8B1175416DCE96

    console.log('\n=== Exemplo 3: Geração RMAC ===');
    // Payload: {"criptopay":true} em base64
    const payload = 'eyJjcmlwdG9wYXkiOnRydWV9';
    const signature = await generateRMAC(payload);
    console.log('Assinatura RMAC:', signature);
    // Esperado: B299E78F

    console.log('\n=== Exemplo 4: Processamento em lote (paralelo) ===');
    const results = await batchProcess([
      { type: '3des', input: '4761120000000148' },
      { type: '3des', input: '5067230000009011' },
      { type: 'rmac', input: payload }
    ]);
    console.log('Resultados em lote:', results);

  } catch (error) {
    console.error('Erro:', error.message);
    process.exit(1);
  }
}
