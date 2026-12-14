function anulla_aggiunta(fig,fig_scenario)

    updatePannelloBode(fig_scenario,tf(1));

    delete(fig);
end