#!/usr/bin/env ruby
# frozen_string_literal: true

##
# Exemplo de uso assíncrono do CLI criptopay em Ruby
#
# Este módulo fornece funções para criptografia 3DES e geração de RMAC
# chamando o binário criptopay de forma assíncrona.

require 'open3'

module Criptopay
  ##
  # Criptografa um número de cartão usando 3DES
  #
  # @param card_number [String] Número do cartão
  # @param key [String, nil] Chave 3DES (opcional, usa CRIPTOPAY_KEY_3DES se não fornecida)
  # @return [String] Número do cartão criptografado em hexadecimal
  # @raise [RuntimeError] Se o comando falhar
  def self.encrypt_3des(card_number, key = nil)
    env = key ? { 'CRIPTOPAY_KEY_3DES' => key } : {}
    stdout, stderr, status = Open3.capture3(env, 'criptopay', '-op', '3des', card_number)

    raise "criptopay error: #{stderr}" unless status.success?

    stdout.strip
  end

  ##
  # Gera assinatura RMAC para um payload
  #
  # @param payload [String] Payload em base64
  # @param key [String, nil] Chave RMAC (opcional, usa CRIPTOPAY_KEY_RMAC se não fornecida)
  # @return [String] Assinatura RMAC em hexadecimal
  # @raise [RuntimeError] Se o comando falhar
  def self.generate_rmac(payload, key = nil)
    env = key ? { 'CRIPTOPAY_KEY_RMAC' => key } : {}
    stdout, stderr, status = Open3.capture3(env, 'criptopay', '-op', 'rmac', payload)

    raise "criptopay error: #{stderr}" unless status.success?

    stdout.strip
  end

  ##
  # Processa múltiplas operações em paralelo usando threads
  #
  # @param operations [Array<Hash>] Array de hashes {type: '3des'|'rmac', input: String, key: String}
  # @return [Array<String>] Array de resultados
  def self.batch_process(operations)
    threads = operations.map do |op|
      Thread.new do
        case op[:type]
        when '3des'
          encrypt_3des(op[:input], op[:key])
        when 'rmac'
          generate_rmac(op[:input], op[:key])
        else
          raise "Unknown operation type: #{op[:type]}"
        end
      end
    end

    threads.map(&:value)
  end
end

# Exemplo de uso se executado diretamente
if __FILE__ == $PROGRAM_NAME
  # Configurar chaves via variáveis de ambiente
  ENV['CRIPTOPAY_KEY_3DES'] = 'F180E06B7A89A88F4A2A52C8EC1C5D1C'
  ENV['CRIPTOPAY_KEY_RMAC'] = '269289DA6EAD0B20928C8F2F2F6BC752'

  puts '=== Exemplo 1: Criptografia 3DES ==='
  encrypted1 = Criptopay.encrypt_3des('4761120000000148')
  puts "Cartão criptografado: #{encrypted1}"
  # Esperado: 53DB70D0CF9A6A1CFAD1298E975ADC1E

  puts "\n=== Exemplo 2: Criptografia 3DES com chave inline ==="
  encrypted2 = Criptopay.encrypt_3des('5067230000009011', 'F180E06B7A89A88F4A2A52C8EC1C5D1C')
  puts "Cartão criptografado: #{encrypted2}"
  # Esperado: 3728AD7EAEE5600A5D8B1175416DCE96

  puts "\n=== Exemplo 3: Geração RMAC ==="
  # Payload: {"criptopay":true} em base64
  payload = 'eyJjcmlwdG9wYXkiOnRydWV9'
  signature = Criptopay.generate_rmac(payload)
  puts "Assinatura RMAC: #{signature}"
  # Esperado: B299E78F

  puts "\n=== Exemplo 4: Processamento em lote (paralelo) ==="
  results = Criptopay.batch_process([
    { type: '3des', input: '4761120000000148' },
    { type: '3des', input: '5067230000009011' },
    { type: 'rmac', input: payload }
  ])
  puts "Resultados em lote: #{results.inspect}"
rescue StandardError => e
  warn "Erro: #{e.message}"
  exit 1
end
