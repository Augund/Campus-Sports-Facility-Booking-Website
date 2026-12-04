document.addEventListener("DOMContentLoaded", function()
{	
	//obtain all cards
	const cards=document.querySelectorAll('.carousel-container .card');
	
	//Center position card lay at the top
	const defaultCard=document.querySelector('.carousel-container .card-center');
	if(defaultCard)
		{
			defaultCard.classList.add('active-card');
		}
	//travers all cards at .carousel-container .card
	cards.forEach(card=>{
		//Bind a function when mouse enter a element
		card.addEventListener('mouseenter', function(){
			//remove all slides active statue
			cards.forEach(del=>del.classList.remove('active-card'));
			
			this.classList.add('active-card');
		});
	});
	//===============================================
});