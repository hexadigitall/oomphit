import { NextResponse } from 'next/server'

export async function GET(req: Request) {
  const { searchParams } = new URL(req.url)
  const location = searchParams.get('location')
  const goal = searchParams.get('goal')
  const level = searchParams.get('level')
  const equipment = searchParams.get('equipment')?.split(',') || []

  try {
    const res = await fetch('https://exercisedb.p.rapidapi.com/exercises?limit=200', {
      headers: {
        'X-RapidAPI-Key': process.env.RAPIDAPI_KEY!,
        'X-RapidAPI-Host': 'exercisedb.p.rapidapi.com'
      },
      next: { revalidate: 3600 }
    })
    let data = await res.json()

    // Location & Equipment filtering
    if (equipment.length) {
      data = data.filter((e:any) => equipment.some(eq => e.equipment.toLowerCase().includes(eq.toLowerCase())) || e.equipment === 'body weight')
    }
    // Goal/Level mapping would be custom - filter via your DB after import
    return NextResponse.json({ count: data.length, ready_to_start: data.slice(0,20), raw: data })
  } catch {
    const fallback = await fetch('https://wger.de/api/v2/exercise/?language=2&limit=100')
    const j = await fallback.json()
    return NextResponse.json(j)
  }
}