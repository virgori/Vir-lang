package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
)

type Vec3 struct{ x, y, z float64 }

func vecSub(a, b Vec3) Vec3       { return Vec3{a.x - b.x, a.y - b.y, a.z - b.z} }
func vecAdd(a, b Vec3) Vec3       { return Vec3{a.x + b.x, a.y + b.y, a.z + b.z} }
func vecScale(a Vec3, s float64) Vec3 { return Vec3{a.x * s, a.y * s, a.z * s} }
func vecDot(a, b Vec3) float64    { return a.x*b.x + a.y*b.y + a.z*b.z }
func vecNorm(a Vec3) Vec3         { return vecScale(a, 1.0/math.Sqrt(vecDot(a, a))) }

func hitSphere(ro, rd, center Vec3, radius float64) float64 {
	oc := vecSub(ro, center)
	b := vecDot(oc, rd)
	c := vecDot(oc, oc) - radius*radius
	disc := b*b - c
	if disc < 0.0 {
		return -1.0
	}
	t := -b - math.Sqrt(disc)
	if t > 0.001 {
		return t
	}
	return -1.0
}

func main() {
	size := 1024
	if len(os.Args) > 1 {
		size, _ = strconv.Atoi(os.Args[1])
	}
	if size < 8 {
		fmt.Println("invalid size")
		os.Exit(1)
	}
	ro := Vec3{0, 0, 0}
	lightDir := vecNorm(Vec3{0.5, 0.8, 0.6})
	s0 := Vec3{-0.6, -0.1, -2.2}
	s1 := Vec3{0.65, 0.1, -2.5}
	s2 := Vec3{0.0, 0.55, -3.0}
	s3 := Vec3{0.0, -101.0, -2.5}
	invSize := 2.0 / float64(size)

	var totalShade, hitCount int64
	for y := 0; y < size; y++ {
		py := 1.0 - (float64(y)+0.5)*invSize
		for x := 0; x < size; x++ {
			px := (float64(x)+0.5)*invSize - 1.0
			rd := vecNorm(Vec3{px, py, -1.5})
			bestT := 1000000.0
			hitIdx := -1
			if t := hitSphere(ro, rd, s0, 0.55); t > 0 && t < bestT { bestT, hitIdx = t, 0 }
			if t := hitSphere(ro, rd, s1, 0.6); t > 0 && t < bestT { bestT, hitIdx = t, 1 }
			if t := hitSphere(ro, rd, s2, 0.5); t > 0 && t < bestT { bestT, hitIdx = t, 2 }
			if t := hitSphere(ro, rd, s3, 100.0); t > 0 && t < bestT { bestT, hitIdx = t, 3 }

			if hitIdx >= 0 {
				hitCount++
				hitPos := vecAdd(ro, vecScale(rd, bestT))
				center := s0
				if hitIdx == 1 { center = s1 } else if hitIdx == 2 { center = s2 } else if hitIdx == 3 { center = s3 }
				normal := vecNorm(vecSub(hitPos, center))
				if ndotl := vecDot(normal, lightDir); ndotl > 0 {
					totalShade += int64(ndotl * 255.0)
				}
			}
		}
	}
	fmt.Printf("%d\n%d\n", hitCount, totalShade)
}
