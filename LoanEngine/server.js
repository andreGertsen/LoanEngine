const http = require('http');
const {datasets} = require("zoau") // import the datasets class from the zoau module
const data = /^\/data\/.*/ // "/data/<member>"
const { spawn } = require("child_process");
const { error } = require('console');
const { stderr, stdout } = require('process');
const querystring = require("querystring");
const { type } = require('os');


const hostname = '0.0.0.0';
const port = process.env.PORT || 0;
let myname = process.env.LOGNAME;

function sendResponse(res, content, code, type){
    res.statusCode = code;
    res.setHeader('Content-type', type || 'text/plain');
    res.end(content);
}

const server = http.createServer((req, res) => {
    const fs = require('fs');

    if(req.url == "/index"){
        if(req.method == "GET"){
            fs.readFile("./html/index.html", (err, html) => {
                if(err){
                    sendResponse(res, 'Error loading page', 500, 'text/plain');
                    return;
                }
                sendResponse(res, html, 200, 'text/html');
            })
        }
    }
    if(req.url == "/index/modtag"){
        if(req.method == "POST"){
            fs.readFile("./html/index.html", (err, html) => {
                if(err){
                    sendResponse(res, 'error', 500, 'text/plain');
                    return;
                }
                
                let body = ""; // variabel der skal gemem siden
                req.on("data", chunk => {
                    body += chunk.toString();
                });
                req.on("end", () => {
                    const parsed = querystring.parse(body);

                    const loanType = parsed.loanTypes;
                    const principal = parsed.principal;
                    const numberOfTerms = parsed.numberOfTerms;
                    const interestRate = parsed.interestRate;

                    // Formater inputs til
                    const record =
                        loanType.toString().padEnd(7, ' ') +
                        numberOfTerms.toString().padStart(3, '0') +
                        Math.round(principal * 10000).toString().padStart(13, '0') +
                        Math.round(interestRate * 10000).toString().padStart(7, '0');
                    
                    const output = record;
                    console.log(output);

                    // Skriv frontend inputs til mainframe input fil
                    const dsn = 'Z78589.INPUT(LOANDATA)';
                    datasets.write(dsn, output)
                        .then(() =>{
                            console.log("Complete");
                            const loanCalcProgram = "Z78589.JCL(LOANCALC)";
                            const job = spawn("jsub", [loanCalcProgram]);
                            
                            job.on("error", (err) => {
                                sendResponse(res, err.message, 500, "text/plain");
                            });
                            
                            // starter nar processen slutter
                            job.on("exit", (code) => {
                                console.log(`Job finished with exit code: ${code}`);
                            });

                            let jobId = ""; // brug job id til at tjekke status pa job
                            job.stdout.on("data", (data) => {
                                const output = data.toString();
                                console.log(output);
                                
                                const match = output.match(/JOB\d+/);
                                if (match) {
                                    jobId = match[0];
                                }
                            });
                            
                            job.on("close", (code) => {
                                console.log(`job submitted. exit code: ${code}`);
                                
                                waitForJob(jobId, () => {
                                    console.log("job done i jes");
                                    readDataset(); // start readDataset nar job id er kommet
                                });
                            });
                        })
                        .catch(err => {
                            console.log("err");
                        });

                        let finished = false;
                        function waitForJob(jobId, done) {
                            const interval = setInterval(() => {
                                const check = spawn("jls", [jobId]); // jls til at tjekke status
                                
                                let output = "";
                                check.stdout.on("data", (data) => {
                                    output += data.toString();
                                });
                                check.on("close", () => {
                                    console.log(`Checking ${jobId}: ${output}`);
                                    if (!finished && (output.includes("CC"))) { // tjek om status indeholder cc
                                        finished = true;
                                        clearInterval(interval);
                                        done();
                                    }
                                });
                            }, 3500);
                        }

                        const dsnOutput = 'Z78589.OUTPUT(LOANOUT)';
                        function parseLine(line) { // opdeler indhold fra tekstfil
                            return [
                                line.substring(0, 3).trim(), // terms
                                line.substring(3, 18), // principal open
                                line.substring(18, 32), // renter
                                line.substring(32, 47), // afdrag
                                line.substring(47, 62), // ydelse
                                line.substring(62, 77) // principal close
                            ];
                        }
                        function readDataset(){
                            datasets.read(dsnOutput).then(contents => {
                                const lines = contents.split('\n').filter(l => l.trim()); // handle nye linjer i dataset
                                const records = lines.map(parseLine); // apply parseLine funktion til array
                                let page = html.toString().replace('{{DATA}}', records); // erstat {{DATA}} i html
                                sendResponse(res,page,200,"text/html");
                            });    
                        }
                })
                
            });
        }
    }
});

server.listen(port, hostname, () => {
  console.log(`Server running at http://${hostname}:${server.address().port}/`);
});