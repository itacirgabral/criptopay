package criptopay

import (
	"encoding/base64"
	"testing"
)

func TestCriptopay3DES(t *testing.T) {
	t.Setenv("CRIPTOPAY_KEY_3DES", "F180E06B7A89A88F4A2A52C8EC1C5D1C")

	tests := []struct {
		name  string
		input string
		want  string
	}{
		{
			name:  "numeroCartao1",
			input: "4761120000000148",
			want:  "53DB70D0CF9A6A1CFAD1298E975ADC1E",
		}, {
			name:  "numeroCartao2",
			input: "5067230000009011",
			want:  "3728AD7EAEE5600A5D8B1175416DCE96",
		}, {
			name:  "numeroCartao3",
			input: "4918019160034602",
			want:  "4BAABB347BFBB721BC24247A25131027",
		}, {
			name:  "numeroCartao4",
			input: "4548814479727229",
			want:  "CB1C3711CB7E95B88C5F7F426C839EED",
		}, {
			name:  "numeroCartao5",
			input: "4918019199883839",
			want:  "4BAABB347BFBB7216BC7A0676B183534",
		}, {
			name:  "numeroCartao6",
			input: "4548817212493017",
			want:  "2098757C33D6034C5BE4A1B0390D6E08",
		}, {
			name:  "numeroCartao7",
			input: "4548812049400004",
			want:  "377F34989CF0AE79857A70AA45F3E4C3",
		}, {
			name:  "numeroCartao8",
			input: "1111111111111117",
			want:  "1D4FC3FAFBBC7736D41DE1F8D69204DD",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Criptopay3DES(tt.input)
			if err != nil {
				t.Fatalf("Criptopay3DES() error = %v", err)
			}
			if got != tt.want {
				t.Errorf("Criptopay3DES() = %v, want %v", got, tt.want)
			}
		})
	}
}

func TestCriptopay3DES_NoKey(t *testing.T) {
	t.Setenv("CRIPTOPAY_KEY_3DES", "")

	_, err := Criptopay3DES("test")
	if err == nil {
		t.Error("Expected error when CRIPTOPAY_KEY is not set, got nil")
	}
}

func TestCriptopayRMAC(t *testing.T) {
	t.Setenv("CRIPTOPAY_KEY_RMAC", "269289DA6EAD0B20928C8F2F2F6BC752")

	jsonData := `{"criptopay":true}`

	data64 := base64.StdEncoding.EncodeToString([]byte(jsonData))

	tests := []struct {
		name  string
		input string
		want  string
	}{
		{
			name:  "simple json payload",
			input: data64,
			want:  "B299E78F",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := CriptopayRMAC(tt.input)
			if err != nil {
				t.Fatalf("CriptopayRMAC() error = %v", err)
			}
			if got != tt.want {
				t.Errorf("CriptopayRMAC() = %v, want %v", got, tt.want)
			}
		})
	}
}

func TestCriptopayRMAC_NoKey(t *testing.T) {
	t.Setenv("CRIPTOPAY_KEY_RMAC", "")

	_, err := CriptopayRMAC("test")
	if err == nil {
		t.Error("Expected error when CRIPTOPAY_KEY_RMAC is not set, got nil")
	}
}
