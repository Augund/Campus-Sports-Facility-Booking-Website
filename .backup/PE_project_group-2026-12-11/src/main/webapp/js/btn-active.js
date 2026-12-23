document.addEventListener("DOMContentLoaded",function(){
	const btn=document.querySelectorAll(".btn.btn-info");
	
	btn.forEach(button=>{
		const originalTxt=button.innerText;
			button.addEventListener("mouseenter",function(){
				this.innerText="Book Now";
			});
			button.addEventListener("mouseleave",function(){
				this.innerText=originalTxt;
			});
	});
});