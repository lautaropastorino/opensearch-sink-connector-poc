#!/bin/bash

./0_build_environment.sh && ./1_create_connector.sh  && ./2_produce_data.sh && sleep 10 && ./3_get_index_data.sh