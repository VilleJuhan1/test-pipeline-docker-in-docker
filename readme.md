# Custom pipeline using a bash script

The pull-and-push.sh script is an automation test that serves a purpose of pulling a Github repository with Dockerfile in it and pushing it to Docker hub. For the script to work you have to have both Git and Docker installed and properly configured.

The code was generated and refactored with the assistance of two separate LLMs (GPT-5 mini, Gemini 2.5 Pro).

## How to use

Go to the project folder and run the following command. Remember to +x if needed. Always review the code before running!

```bash
#chmod +x pull-and-push.sh
./pull-and-push.sh githubusername/repositoryname dockerusername/repositoryname
```

If there are no errors, a new image should appear at the target repository.
