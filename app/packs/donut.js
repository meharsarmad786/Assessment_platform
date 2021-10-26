import * as d3 from "d3";

// set the dimensions and margins of the graph
const width = 450,
    height = 450;

// The radius of the pieplot is half the width or half the height (smallest one). I subtract a bit of margin.
const radius = Math.min(width, height) / 2
window.onload = function(){
  const collaboration = document.querySelector('[data-collaboration-total]') && document.querySelector('[data-collaboration-total]').getAttribute('data-collaboration-total');
  const communication = document.querySelector('[data-communication-total]') && document.querySelector('[data-communication-total]').getAttribute('data-communication-total');
  const education = document.querySelector('[data-education-total]') && document.querySelector('[data-education-total]').getAttribute('data-education-total');
  const practice_and_policy = document.querySelector('[data-practice_and_policy-total]') && document.querySelector('[data-practice_and_policy-total]').getAttribute('data-practice_and_policy-total');

  const collaboration_completed = document.querySelector('[data-collaboration-completed]') && document.querySelector('[data-collaboration-completed]').getAttribute('data-collaboration-completed');
  const communication_completed = document.querySelector('[data-communication-completed]') && document.querySelector('[data-communication-completed]').getAttribute('data-communication-completed');
  const education_completed = document.querySelector('[data-education-completed]') && document.querySelector('[data-education-completed]').getAttribute('data-education-completed');
  const practice_and_policy_completed = document.querySelector('[data-practice_and_policy-completed]') && document.querySelector('[data-practice_and_policy-completed]').getAttribute('data-practice_and_policy-completed');

  const collaboration_total = (Number.isNaN(parseInt(collaboration_completed)) ? 0 : parseInt(collaboration_completed))
  const communication_total = (Number.isNaN(parseInt(communication_completed)) ? 0 : parseInt(communication_completed))
  const education_total = (Number.isNaN(parseInt(education_completed)) ? 0 : parseInt(education_completed))
  const practice_and_policy_total = (Number.isNaN(parseInt(practice_and_policy_completed)) ? 0 : parseInt(practice_and_policy_completed))

  const total = document.querySelector('[data-action-plan-item-total]') && document.querySelector('[data-action-plan-item-total]').getAttribute('data-action-plan-item-total');
  const total_complete = collaboration_total + communication_total + education_total + practice_and_policy_total

  console.log(parseInt(collaboration_total))
  console.log(parseInt(communication_total))
  console.log(Number.isNaN(parseInt(education_total)))
  console.log(parseInt(practice_and_policy_total))


  console.log(typeof 'total_complete')

  const collaboration_blue = "#AFDAE6"
  const communication_pink = "#F1C9DC"
  const education_green = "#C8DCD0"
  const practice_and_policy_yellow = "#F9DD4B"

  // append the svg object to the div called 'my_dataviz'
  const svg = d3.select("#thing")
    .append("svg")
      .attr("viewBox", `0 0 ${width} ${height}`)
      .attr("preserveAspectRatio", "xMidYMid meet")
    .append("g")
      .attr("transform", `translate(${width / 2},${height / 2})`);

  // Create dummy data
  const data = {a: collaboration, b: communication, c: education, d:practice_and_policy}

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
    .text(`${total_complete}/${total}`)
    .style("text-anchor", "middle")
    .style("dominant-baseline", "hanging")
    .attr("y", -10)
    .attr("font-size", "80px")
    .attr("font-family", "Inter")
    .attr("font-weight", "600")

  // Build the pie chart: Basically, each part of the pie is a path that we build using the arc function.
  svg
    .selectAll('whatever')
    .data(data_ready)
    .join('path')
    .attr('d', d3.arc()
      .innerRadius(160)         // This is the size of the donut hole
      .outerRadius(radius)
    )
    .attr('fill', d => color(d.data[0]))
}