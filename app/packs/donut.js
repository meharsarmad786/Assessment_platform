import * as d3 from "d3";

window.makeDonut = function(categories, total_count){
  // set the dimensions and margins of the graph
  const width = 450,
        height = 450;

  // The radius of the pieplot is half the width or half the height (smallest one). I subtract a bit of margin.
  const radius = Math.min(width, height) / 2;

  const collaboration = categories.find(category => category.name === "collaboration");
  const communication = categories.find(category => category.name === "communication");
  const education = categories.find(category => category.name === "education");
  const practice_and_policy = categories.find(category => category.name === "practice_and_policy");

  // this is used for the completed mark total
  const total_complete = parseInt(collaboration.completed_count) + parseInt(communication.completed_count) + parseInt(education.completed_count) + parseInt(practice_and_policy.completed_count);

  // these are the colours used for the arc segments
  const collaboration_blue = "#AFDAE6";
  const communication_pink = "#F1C9DC";
  const education_green = "#C8DCD0";
  const practice_and_policy_yellow = "#F9DD4B";

  // append the svg object to the div called 'my_dataviz'
  const svg = d3.select("#category-donut-container")
    .append("svg")
      .attr("viewBox", `0 0 ${width} ${height}`)
      .attr("preserveAspectRatio", "xMidYMid meet")
    .append("g")
      .attr("transform", `translate(${width / 2},${height / 2})`);

  // Create data
  const data = { a: collaboration.total_count, b: communication.total_count, c: education.total_count, d:practice_and_policy.total_count }

  // set the color scale
  const color = d3.scaleOrdinal()
    .range([collaboration_blue, communication_pink, education_green, practice_and_policy_yellow])

  // Compute the position of each group on the pie.
  // .sort call stops d3 from sorting in numerical order
  const pie = d3.pie()
    .sort((a, b) => -1)
    .value(d=>d[1])

  const data_ready = pie(Object.entries(data));

  svg
    .append("text")
    .text("Completed")
    .style("text-anchor", "middle")
    .style("dominant-baseline", "auto")
    .attr("y", -35)
    .attr("font-size", "30px")
    .attr("font-family", "Raleway")
    .attr("font-weight", "400")

  svg
    .append("text")
    .text(`${total_complete}/${total_count}`)
    .style("text-anchor", "middle")
    .style("dominant-baseline", "hanging")
    .attr("y", -10)
    .attr("font-size", "80px")
    .attr("font-family", "Inter")
    .attr("font-weight", "600")

  // Build the pie chart: Basically, each part of the pie is a path that we build using the arc function.
  svg
    .selectAll('donut-arc')
    .data(data_ready)
    .join('path')
    .attr('d', d3.arc()
      .innerRadius(160)         // This is the size of the donut hole
      .outerRadius(radius)
    )
    .attr('fill', d => color(d.data[0]))
}