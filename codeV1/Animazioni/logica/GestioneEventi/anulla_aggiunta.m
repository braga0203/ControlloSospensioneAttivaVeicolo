function anulla_aggiunta(fig,fig_scenario,pnlPlots)

    updatePannelloBode(pnlPlots, fig_scenario,tf(1));

    delete(fig);
end