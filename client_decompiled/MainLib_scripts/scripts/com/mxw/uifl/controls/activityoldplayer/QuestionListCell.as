package com.mxw.uifl.controls.activityoldplayer
{
   import com.mxw.common.API;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class QuestionListCell extends Sprite
   {
      
      private var _bg:Sprite;
      
      private var _prizetf:MGlowLabel;
      
      private var _totaltf:MGlowLabel;
      
      private var _id:int;
      
      private var _startNpcNametf:MGlowLabel;
      
      private var _nametf:MGlowLabel;
      
      public function QuestionListCell()
      {
         super();
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_RankListBg") as Class;
         this._bg = new _loc1_();
         this._bg.width = 405;
         this._bg.x = 5;
         addChild(this._bg);
         this._nametf = this.createTf("",10,0);
         this._nametf.setSize(100,20);
         addChild(this._nametf);
         this._startNpcNametf = this.createTf("",130,0);
         this._startNpcNametf.setSize(60,20);
         this._startNpcNametf.color = UIConfig.UI_GREEN;
         this._startNpcNametf.underline = true;
         this._startNpcNametf.useHandCursor = this._startNpcNametf.buttonMode = true;
         addChild(this._startNpcNametf);
         this._startNpcNametf.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseHandler,false,0,true);
         this._startNpcNametf.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseHandler,false,0,true);
         this._startNpcNametf.addEventListener(MouseEvent.CLICK,this.onMouseHandler,false,0,true);
         this._totaltf = this.createTf("",235,0);
         this._totaltf.setSize(60,20);
         addChild(this._totaltf);
         this._prizetf = this.createTf("",310,0);
         this._prizetf.setSize(100,20);
         addChild(this._prizetf);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get totaltf() : String
      {
         return this._totaltf.text;
      }
      
      private function onMouseHandler(param1:MouseEvent) : void
      {
         var _loc2_:QuestInfoData = null;
         var _loc3_:Array = null;
         switch(param1.type)
         {
            case "click":
               _loc2_ = new QuestInfoData(this.id);
               _loc3_ = _loc2_.getQuestPoint();
               if(!_loc2_.isLoopQuest() && _loc3_ != null)
               {
                  API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_ACCEPT_QUEST,_loc2_);
               }
               break;
            case "mouseOver":
               this._startNpcNametf.color = UIConfig.UI_RED;
               break;
            case "mouseOut":
               this._startNpcNametf.color = UIConfig.UI_GREEN;
         }
      }
      
      public function set totaltf(param1:String) : void
      {
         this._totaltf.text = param1;
      }
      
      public function set prizetf(param1:String) : void
      {
         this._prizetf.text = param1;
      }
      
      public function set bg(param1:Boolean) : void
      {
         this._bg.visible = param1;
      }
      
      public function set nameft(param1:String) : void
      {
         this._nametf.text = param1;
      }
      
      private function createTf(param1:String, param2:int, param3:int) : MGlowLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.color = UIConfig.UI_WHITE;
         _loc4_.align = "center";
         _loc4_.setPosition(param2,param3);
         _loc4_.text = param1;
         return _loc4_;
      }
      
      public function set id(param1:int) : void
      {
         this._id = param1;
      }
      
      public function set startNpcNametf(param1:String) : void
      {
         this._startNpcNametf.text = param1;
      }
   }
}

