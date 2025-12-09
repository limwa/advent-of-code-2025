use std::{fmt, fs, io, time};
use clap::Parser;

#[derive(Parser, Debug)]
#[clap(version, about)]
struct Args {
    #[clap(long)]
    part: u8,
}

fn read_input() -> io::Result<String> {
    fs::read_to_string("input.txt")
}

fn measure<T>(f: impl FnOnce() -> T) -> (time::Duration, T) {
    let start = time::Instant::now();
    let result = f();
    
    (start.elapsed(), result)
}

pub fn run<T: fmt::Debug>(
    part1: impl FnOnce(String) -> T,
    part2: impl FnOnce(String) -> T,
) {
    let args = Args::parse();
   
    let (duration, output) = measure(|| {
        let input = read_input().expect("input.txt file not found");
        
        match args.part {
            1 => part1(input),
            2 => part2(input),
            _ => panic!("Invalid part number"),
        }
    });
    
    println!("Took {:?} to run", duration);
    println!("Output: {:?}", output);
}