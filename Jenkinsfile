pipeline {
    agent any

    environment {
        SNOWFLAKE_ACCOUNT = credentials('snowflake-account')
        SNOWFLAKE_USER = credentials('snowflake-user')
        SNOWFLAKE_PASSWORD = credentials('snowflake-password')
        SNOWFLAKE_DATABASE = 'your_database_name'  // Replace with your database
        SNOWFLAKE_SCHEMA = 'your_schema_name'      // Replace with your schema
        SNOWFLAKE_WAREHOUSE = 'your_warehouse_name' // Replace with your warehouse
    }

    stages {
        stage('Checkout') {
            steps {
                // Checkout your repository
                checkout scm
            }
        }

        stage('Deploy SQL Files') {
            steps {
                script {
                    // Find all .sql files and execute them
                    def sqlFiles = findFiles(glob: '**/*.sql')
                    sqlFiles.each { file ->
                        echo "Executing ${file.path}"
                        bat """
                            snowsql -a ${SNOWFLAKE_ACCOUNT} -u ${SNOWFLAKE_USER} -p ${SNOWFLAKE_PASSWORD} -d ${SNOWFLAKE_DATABASE} -s ${SNOWFLAKE_SCHEMA} -w ${SNOWFLAKE_WAREHOUSE} -f ${file.path}
                        """
                    }
                }
            }
        }
    }

    post {
        always {
            echo 'Pipeline completed.'
        }
        failure {
            echo 'Pipeline failed.'
        }
    }
}