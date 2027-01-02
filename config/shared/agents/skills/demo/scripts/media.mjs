import { execFileSync } from 'node:child_process'

export const h264 = [
  '-an',
  '-c:v',
  'libx264',
  '-preset',
  'veryfast',
  '-crf',
  '16',
  '-pix_fmt',
  'yuv420p',
  '-movflags',
  '+faststart',
]

export function probe(output) {
  return JSON.parse(
    execFileSync('ffprobe', [
      '-v',
      'error',
      '-count_frames',
      '-select_streams',
      'v:0',
      '-show_entries',
      'stream=width,height,codec_name,avg_frame_rate,nb_read_frames,duration',
      '-of',
      'json',
      output,
    ]),
  ).streams[0]
}
