# Criptopay

Biblioteca Go para funções criptográficas necessárias para comunicação com a [Entrepay](https://developers.entrepay.com.br/webservice-integracao-payment-facilitator) como subadquirente.

## Funcionalidades

- **Criptopay3DES**: Criptografia 3DES-EDE-CBC com zero IV e zero padding
- **CriptopayRMAC**: Geração de Retail MAC (T24V1) para validação de mensagens

## Configuração

As funções criptográficas requerem chaves definidas em variáveis de ambiente, as de homologação seriam:

- CRIPTOPAY_KEY_3DES = "F180E06B7A89A88F4A2A52C8EC1C5D1C"
- CRIPTOPAY_KEY_RMAC = "269289DA6EAD0B20928C8F2F2F6BC752"

## Build install
Se possuir golang
```bash
# Compilar o binário em bin/criptopay
make build

# Instalar no GOPATH/bin
make install
```
Se possuir docker
```bash
# Gerar todos os pacotes usando apenas Docker
make release-docker
```
Os binários e pacotes são gerador na pasta`./dist`

Também mantemos uma versão empacotada por nós [página de releases](https://github.com/itacirgabral/criptopay/releases), que pode ser instalada da seguinte forma:

```bash
# Debian/Ubuntu
sudo dpkg -i criptopay_*_amd64.deb

# Fedora/RHEL/CentOS
sudo rpm -i criptopay_*_x86_64.rpm

# Alpine Linux
sudo apk add --allow-untrusted criptopay_*_x86_64.apk
```

## Uso via CLI

### 3DES - Criptografia de Cartão

```bash
# Definir a chave
export CRIPTOPAY_KEY_3DES="F180E06B7A89A88F4A2A52C8EC1C5D1C"

# Criptografar número de cartão
./bin/criptopay -op 3des "4761120000000148"
# Saída: 53DB70D0CF9A6A1CFAD1298E975ADC1E

# Outro exemplo
./bin/criptopay -op 3des "5067230000009011"
# Saída: 3728AD7EAEE5600A5D8B1175416DCE96

# Inline (chave definida no comando)
CRIPTOPAY_KEY_3DES="F180E06B7A89A88F4A2A52C8EC1C5D1C" ./bin/criptopay -op 3des "4918019160034602"
# Saída: 4BAABB347BFBB721BC24247A25131027
```

### RMAC - Assinatura de Payload

```bash
# Definir a chave
export CRIPTOPAY_KEY_RMAC="269289DA6EAD0B20928C8F2F2F6BC752"

# Gerar MAC para payload base64
./bin/criptopay -op rmac "$(echo -n '{"criptopay":true}' | base64)"
# Saída: B299E78F

# Inline
CRIPTOPAY_KEY_RMAC="269289DA6EAD0B20928C8F2F2F6BC752" ./bin/criptopay -op rmac "$(echo -n '{"criptopay":true}' | base64)"
# Saída: B299E78F
```

## Exemplos de Integração

Exemplos de uso do CLI `criptopay` em diferentes linguagens de programação:

- **Node.js**: [examples/node.js](examples/node.js)
- **Ruby**: [examples/ruby.rb](examples/ruby.rb)
- **Delphi**: [examples/delphi.pas](examples/delphi.pas)

## Licença

Este projeto está licenciado sob a [Licença MIT](LICENSE).
