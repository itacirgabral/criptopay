package main

import (
	"flag"
	"fmt"
	"os"

	"github.com/itacirgabral/criptopay"
)

var (
	version = "dev"
	commit  = "none"
	date    = "unknown"
)

func main() {
	opFlag := flag.String("op", "", "Operation: 3des or rmac")
	versionFlag := flag.Bool("version", false, "Show version information")
	flag.Parse()

	if *versionFlag {
		fmt.Printf("criptopay %s (commit: %s, built: %s)\n", version, commit, date)
		os.Exit(0)
	}

	if *opFlag == "" {
		fmt.Fprintln(os.Stderr, "Error: -op flag is required (3des or rmac)")
		flag.Usage()
		os.Exit(1)
	}

	args := flag.Args()
	if len(args) != 1 {
		fmt.Fprintf(os.Stderr, "Error: expected exactly one argument, got %d\n", len(args))
		flag.Usage()
		os.Exit(1)
	}

	input := args[0]

	switch *opFlag {
	case "3des":
		result, err := criptopay.Criptopay3DES(input)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
		fmt.Println(result)

	case "rmac":
		result, err := criptopay.CriptopayRMAC(input)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
		fmt.Println(result)

	default:
		fmt.Fprintf(os.Stderr, "Error: unknown operation '%s'. Valid operations: 3des, rmac\n", *opFlag)
		os.Exit(1)
	}
}
