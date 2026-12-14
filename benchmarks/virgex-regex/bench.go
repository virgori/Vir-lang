package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"
	"time"
)

const (
	defaultIterations       = 1000
	defaultWarmupIterations = 50
)

func positiveArg(index, fallback int) int {
	if len(os.Args) <= index {
		return fallback
	}
	value, err := strconv.Atoi(os.Args[index])
	if err != nil || value < 1 {
		fmt.Fprintln(os.Stderr, "iterations must be positive integers")
		os.Exit(2)
	}
	return value
}

func runFullMatch(pattern *regexp.Regexp, text string, iterations int) int {
	checksum := 0
	for range iterations {
		if pattern.MatchString(text) {
			checksum++
		}
	}
	return checksum
}

func runSearch(pattern *regexp.Regexp, text string, iterations int) int {
	checksum := 0
	for range iterations {
		if pattern.MatchString(text) {
			checksum++
		}
	}
	return checksum
}

func runFindAll(pattern *regexp.Regexp, text string, iterations int) int {
	checksum := 0
	for range iterations {
		checksum += len(pattern.FindAllString(text, -1))
	}
	return checksum
}

func measure(name string, iterations int, operation func() int) {
	started := time.Now()
	checksum := operation()
	elapsed := time.Since(started).Nanoseconds()
	fmt.Printf("RESULT implementation=go workload=%s iterations=%d checksum=%d elapsed_ns=%d\n",
		name, iterations, checksum, elapsed)
}

func main() {
	iterations := positiveArg(1, defaultIterations)
	warmupIterations := positiveArg(2, defaultWarmupIterations)

	plate := regexp.MustCompile(`^[A-Z]{2}-[0-9]{5}$`)
	digits := regexp.MustCompile(`[0-9]{8}`)
	triples := regexp.MustCompile(`[0-9]{3}`)
	lateHit := strings.Repeat("a", 512) + "12345678"
	searchMiss := strings.Repeat("a", 520)
	dense := strings.Repeat("abc123def456ghi789jkl012", 16)

	_ = runFullMatch(plate, "HN-12345", warmupIterations)
	_ = runFullMatch(plate, "hn-12345", warmupIterations)
	_ = runSearch(digits, lateHit, warmupIterations)
	_ = runSearch(digits, searchMiss, warmupIterations)
	_ = runFindAll(triples, dense, warmupIterations)

	measure("fullmatch_hit", iterations, func() int {
		return runFullMatch(plate, "HN-12345", iterations)
	})
	measure("fullmatch_miss", iterations, func() int {
		return runFullMatch(plate, "hn-12345", iterations)
	})
	measure("search_late_hit", iterations, func() int {
		return runSearch(digits, lateHit, iterations)
	})
	measure("search_miss", iterations, func() int {
		return runSearch(digits, searchMiss, iterations)
	})
	measure("find_all_dense", iterations, func() int {
		return runFindAll(triples, dense, iterations)
	})
}
