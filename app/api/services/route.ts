import { createService } from "@/controllers/services/createService"
import ServiceCreationRequestSchema from "@/types/dto/serviceCreationRequest"
import { getUser, isPrivileged } from "@/utils/authentication"
import { getFirstError } from "@/utils/getFirstZodError"
import { NextRequest, NextResponse } from "next/server"

export async function GET() {

}

export async function POST(request : NextRequest){

    const user = await getUser(request)

    if(!user){
        return NextResponse.json(
            {
                message:"Unauthorized"
            },
            {
                status:401
            }
        )
    }

    if(!await isPrivileged(request,"service:create" )){
        return NextResponse.json(
            {
                message:"Forbidden"
            },
            {
                status:403
            }
        )
    }

    const body = await request.json()

    const validationResult = ServiceCreationRequestSchema.safeParse(body)

    if(!validationResult.success){
        const message = getFirstError(validationResult.error)

        return NextResponse.json(
            {
                message : message
            },
            {
                status : 400
            }
        )
    }

    try{
        await createService(validationResult.data)

        return NextResponse.json(
            {
                message:"Service Created Successfully"
            },
            {
                status:201
            }
        )



    }catch(error){
        if(error instanceof Error){
            return NextResponse.json(
                {
                    message : error.message
                },
                {
                    status : 400
                }
            )
        }
        return NextResponse.json(
            {
                message : "Internal server error"
            },
            {
                status : 500
            }
        )
    }
}
export async function PUT(){
}

export async function DELETE(){

}
