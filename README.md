# BOSS

## Dependencies

You will need cmake and a (reasonably new) C++ compiler (the BOSS core requires C++ 17).

### MacOS

Assuming you already have a working installation of homebrew, just run

```bash
brew install cmake
```

## Creating a new Engine

Let's assume you want to create an engine called ReferenceEngine

```bash
git clone git@github.com:symbol-store/BOSS.git
cmake -P BOSS/CreateNewEngine.cmake -- ReferenceEngine
cmake -S ReferenceEngine -B build
cmake --build build
```

## Running an existing engine

This example needs CMake 3.28 or newer, because ArrowComputeEngine requires it.

```bash
git clone https://github.com/symbol-store/BOSS
cmake -S BOSS -B build -DBOSS_DEFAULT_ENGINES=ArrowCompute
cmake --build build
cd build
curl -sL 'https://github.com/owid/covid-19-data/blob/master/public/data/owid-covid-data.csv?raw=true' \
  | cut -d, -f1,4,12 > owid-covid-data.csv
./boss -p '(ToStatus (Name (Materialize (OrderBy (Project (Load "owid-covid-data.csv") iso_code date (Int date) new_cases_per_million) (keys iso_code |cast(date, {to_type=int32, allow_int_overflow=true, allow_time_truncate=true, allow_time_overflow=true, allow_decimal_truncate=true, allow_float_truncate=true, allow_invalid_utf8=true})|))) sorted))' -p '(Join (GroupBy (Name (Pairwise (Cumulate (ByName sorted) (sum new_cases_per_million)) smoothed_new_cases_per_million |sum(new_cases_per_million)| 7) smoothed) (max smoothed_new_cases_per_million) date) (ByName smoothed) (Equal date date) (Equal |max(smoothed_new_cases_per_million)| smoothed_new_cases_per_million))'
```

`BOSS_DEFAULT_ENGINES` lists the default engine pipeline by the engine names that
`SetDefaultEnginePipeline` takes: CMake builds `ArrowCompute` from the repository
`symbol-store/ArrowComputeEngine`, and BOSS loads it from `libArrowComputeEngine.so`. A bracket
group such as `[RefinableSynopsis;RecordQuery]` becomes the pipeline entry
`(RefinableSynopsis RecordQuery)`. The arguments of a group are symbols, integers, `"strings"`
that contain neither `\` nor `"`, and further groups. Quote the whole value in the shell, which
would otherwise split it at each `;`:

```bash
cmake -S BOSS -B build '-DBOSS_DEFAULT_ENGINES=[RefinableSynopsis;RecordQuery];ArrowCompute'
```

## Testing your engine

```bash
./build/deps/bin/Tests --library build/libReferenceEngine.so
```

Obviously, many tests will fail and you need to implement whatever functionality you would like your engine to support.

## Running the Scheme tests

The Scheme-level tests live in `Tests/repl-tests.scm` and use the `(chibi test)` framework. Run them with the `boss` binary from the directory that contains the `BOSS` clone and `build`:

```bash
./build/deps/bin/boss BOSS/Tests/repl-tests.scm
```

The test file calls `(test-exit)` at the end, so the process exits with a non-zero status if any tests fail.

## Using the Chibi Scheme REPL

After building, you can evaluate BOSS expressions interactively using the `boss` binary:

```bash
./build/deps/bin/boss -p '(ResetEngines)' -p '9' -p '"howdie"' -p '(Plus 9 1)'
```

- `-p` evaluates a BOSS expression and prints the result

To evaluate expressions using an engine, load it first with `SetDefaultEnginePipeline`, then call `-p` as usual:

```bash
./build/deps/bin/boss -p '(SetDefaultEnginePipeline "build/libReferenceEngine.so")' -p '(Plus 8 1 4 9)'
```
