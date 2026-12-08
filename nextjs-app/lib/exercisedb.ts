export type LocationType = 'Full Gym' | 'Minimal Equipment' | 'Dumbbell Only' | 'Zero Equipment'
export type GoalType = 'Strength' | 'Hypertrophy' | 'Endurance' | 'Fat Loss' | 'Mobility'
export type LevelType = 'Beginner' | 'Intermediate' | 'Advanced'

export type Exercise = {
  id: string
  name: string
  location: LocationType[]
  goal: GoalType[]
  level: LevelType
  bodyPart: string
  target: string
  equipment: string[]
  youtubeId: string
  description: string
  instructions: string[]
  benefits: string[]
  substitution?: { need: string; alternative: string; alternativeId: string }
}

export const equipmentList = ['Barbell','Bench','Dumbbells','Resistance Bands','Pull-up Bar','Treadmill','Kettlebell','Cable Machine','Floor Mat','None']

export const plans = [
  { id:'p1', title:'Full Gym Hypertrophy - PPL Beginner', location:'Full Gym', goal:'Hypertrophy', level:'Beginner', duration:'45 min', equipmentNeeded:['Barbell','Bench','Dumbbells'], youtubeId:'U3HlEF_E9fo', howItWorks:'Push/Pull/Legs split using barbells, cables, machines. Progressive overload via weight.' },
  { id:'p2', title:'Minimal Equipment Fat Loss Circuit', location:'Minimal Equipment', goal:'Fat Loss', level:'Intermediate', duration:'25 min', equipmentNeeded:['Bench','Resistance Bands','Treadmill'], youtubeId:'gC_L9qAHVJ8', howItWorks:'40s work / 20s rest bench & band circuits + treadmill intervals.' },
  { id:'p3', title:'Dumbbell Only Full Body Burner', location:'Dumbbell Only', goal:'Fat Loss', level:'Beginner', duration:'22 min', equipmentNeeded:['Dumbbells'], youtubeId:'yTWOQkNqR3A', howItWorks:'Dumbbell only, time-under-tension, full body burner.' },
  { id:'p4', title:'Zero Equipment Pure Calisthenics', location:'Zero Equipment', goal:'Strength', level:'Beginner', duration:'18 min', equipmentNeeded:['None'], youtubeId:'IHpV1m0Gv7o', howItWorks:'Pure push-ups, squats, lunges, planks - anywhere.' },
  { id:'p5', title:'Zero Equipment Mobility - Tai Chi Flow', location:'Zero Equipment', goal:'Mobility', level:'Beginner', duration:'15 min', equipmentNeeded:['None'], youtubeId:'4pKly2JojMw', howItWorks:'Slow Tai Chi flows, 4-4 breathing, joint-friendly mobility.' },
]