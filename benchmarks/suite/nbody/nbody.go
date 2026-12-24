package main

import (
	"fmt"
	"math"
	"os"
	"strconv"
)

const solarMass = 4 * math.Pi * math.Pi
const daysPerYear = 365.24

var b = [5][7]float64{
	{0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*solarMass},
	{4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694*daysPerYear, 0.00769901118419740425*daysPerYear, -0.0000690460016972063023*daysPerYear, 0.000954791938424326609*solarMass},
	{8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411*daysPerYear, 0.00499852801234917238*daysPerYear, 0.0000230417297573763929*daysPerYear, 0.000285885980666130812*solarMass},
	{12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618*daysPerYear, 0.00237847173959480950*daysPerYear, -0.0000296589568540237556*daysPerYear, 0.0000436624404335156298*solarMass},
	{15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322*daysPerYear, 0.00162824170038242295*daysPerYear, -0.0000951592254519715870*daysPerYear, 0.0000515138902046611451*solarMass},
}

func energy() float64 {
	e := 0.0
	for i := 0; i < 5; i++ {
		e += 0.5 * b[i][6] * (b[i][3]*b[i][3] + b[i][4]*b[i][4] + b[i][5]*b[i][5])
		for j := i + 1; j < 5; j++ {
			dx, dy, dz := b[i][0]-b[j][0], b[i][1]-b[j][1], b[i][2]-b[j][2]
			e -= b[i][6] * b[j][6] / math.Sqrt(dx*dx+dy*dy+dz*dz)
		}
	}
	return e
}

func advance(dt float64) {
	for i := 0; i < 5; i++ {
		for j := i + 1; j < 5; j++ {
			dx, dy, dz := b[i][0]-b[j][0], b[i][1]-b[j][1], b[i][2]-b[j][2]
			d2 := dx*dx + dy*dy + dz*dz
			mag := dt / (d2 * math.Sqrt(d2))
			b[i][3] -= dx * b[j][6] * mag
			b[i][4] -= dy * b[j][6] * mag
			b[i][5] -= dz * b[j][6] * mag
			b[j][3] += dx * b[i][6] * mag
			b[j][4] += dy * b[i][6] * mag
			b[j][5] += dz * b[i][6] * mag
		}
	}
	for i := 0; i < 5; i++ {
		b[i][0] += dt * b[i][3]
		b[i][1] += dt * b[i][4]
		b[i][2] += dt * b[i][5]
	}
}

func main() {
	steps := 5000000
	if len(os.Args) > 1 {
		steps, _ = strconv.Atoi(os.Args[1])
	}
	if steps < 1 {
		fmt.Println("invalid steps")
		os.Exit(1)
	}
	px, py, pz := 0.0, 0.0, 0.0
	for i := 0; i < 5; i++ {
		px += b[i][3] * b[i][6]
		py += b[i][4] * b[i][6]
		pz += b[i][5] * b[i][6]
	}
	b[0][3], b[0][4], b[0][5] = -px/solarMass, -py/solarMass, -pz/solarMass
	fmt.Println(int64(energy() * 1000000000.0))
	for s := 0; s < steps; s++ {
		advance(0.01)
	}
	fmt.Println(int64(energy() * 1000000000.0))
}
